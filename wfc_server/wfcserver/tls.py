"""Build the SSL context for the HTTPS endpoint (NAS login + Mystery Gift over TLS).

The DS/Wii SSL stack is old: 1024-bit RSA, SHA-1, TLS 1.0 and legacy ciphers. Modern OpenSSL rejects all
of that by default, so the context here drops the security level and allows the old protocols. None of
this affects the plain-HTTP services; it only applies when https_port and a certificate are configured.

`https_cert` may be a PEM certificate (with `https_key` the PEM key) or a PKCS#12 / PFX bundle (then
`https_p12_password` unlocks it and `https_key` is ignored). A .p12 is converted to PEM in memory at
startup; the key never touches disk except in a 0600 temp file that is deleted as soon as it is loaded.
"""

import logging
import os
import ssl
import subprocess
import tempfile

log = logging.getLogger("wfc.tls")


def _looks_like_p12(path):
    return path.lower().endswith((".p12", ".pfx"))


def _p12_to_pem(path, password):
    """Return a single PEM string: private key + leaf certificate + any chain certificates."""
    # Preferred: the openssl CLI, which almost every host has. OpenSSL 3 needs -legacy for the old
    # RC2-40 encryption these bundles use; OpenSSL 1.1 has neither the flag nor the need, so try both.
    for extra in (["-legacy"], []):
        try:
            out = subprocess.run(
                ["openssl", "pkcs12", "-in", path, "-nodes", "-passin", "stdin", *extra],
                input=(password + "\n").encode(), capture_output=True, timeout=30)
        except (FileNotFoundError, subprocess.TimeoutExpired):
            break
        if out.returncode == 0 and b"-----BEGIN" in out.stdout:
            return _only_pem_blocks(out.stdout.decode("latin-1"))
    # Fallback: the cryptography library if it is installed.
    try:
        from cryptography.hazmat.primitives import serialization
        from cryptography.hazmat.primitives.serialization import pkcs12
    except ImportError as e:
        raise RuntimeError(
            "cannot read the PKCS#12 bundle: the openssl command failed and the 'cryptography' package "
            "is not installed. Install openssl, or convert the .p12 to PEM yourself (see the README).") from e
    key, cert, chain = pkcs12.load_key_and_certificates(open(path, "rb").read(),
                                                        password.encode() if password else None)
    parts = [key.private_bytes(serialization.Encoding.PEM, serialization.PrivateFormat.TraditionalOpenSSL,
                               serialization.NoEncryption())]
    if cert is not None:
        parts.append(cert.public_bytes(serialization.Encoding.PEM))
    for extra in chain or []:
        parts.append(extra.public_bytes(serialization.Encoding.PEM))
    return b"".join(parts).decode("latin-1")


def _only_pem_blocks(text):
    """Keep just the -----BEGIN/END----- blocks, dropping openssl's bag-attribute comment lines."""
    out, keep = [], False
    for line in text.splitlines():
        if line.startswith("-----BEGIN"):
            keep = True
        if keep:
            out.append(line)
        if line.startswith("-----END"):
            keep = False
    return "\n".join(out) + "\n"


def _relax(ctx):
    """Allow the DS's old TLS: lowest protocol version, legacy ciphers, security level 0."""
    try:
        ctx.minimum_version = ssl.TLSVersion.MINIMUM_SUPPORTED
    except (ValueError, AttributeError):
        pass
    for opt in ("OP_NO_TLSv1", "OP_NO_TLSv1_1", "OP_NO_SSLv3"):
        ctx.options &= ~getattr(ssl, opt, 0)
    ctx.options &= ~getattr(ssl, "OP_NO_RENEGOTIATION", 0)
    ctx.check_hostname = False
    ctx.verify_mode = ssl.CERT_NONE
    for ciphers in ("ALL:@SECLEVEL=0", "DEFAULT@SECLEVEL=0", "ALL"):
        try:
            ctx.set_ciphers(ciphers)
            break
        except ssl.SSLError:
            continue


def build_context(cfg):
    """Return an SSLContext for the HTTPS listener, or None if HTTPS is not fully configured."""
    if not cfg.https_port or not cfg.https_cert:
        return None
    if not os.path.exists(cfg.https_cert):
        log.error("https_cert not found: %s — HTTPS disabled", cfg.https_cert)
        return None

    ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    _relax(ctx)

    if _looks_like_p12(cfg.https_cert):
        pem = _p12_to_pem(cfg.https_cert, cfg.get("https_p12_password", "") or "")
        tmp = tempfile.NamedTemporaryFile(mode="w", suffix=".pem", delete=False)
        try:
            os.chmod(tmp.name, 0o600)
            tmp.write(pem)
            tmp.flush()
            tmp.close()
            ctx.load_cert_chain(tmp.name)
        finally:
            os.unlink(tmp.name)
        log.info("HTTPS using PKCS#12 bundle %s", cfg.https_cert)
    else:
        key = cfg.https_key or None
        ctx.load_cert_chain(cfg.https_cert, key)
        log.info("HTTPS using certificate %s", cfg.https_cert)
    return ctx
