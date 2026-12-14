// The ROM names this file arc_tool.c.
#include "types.h"
#include "gfl/archive/archive_arc_tool.h"
#include "gfl/gfl_gf_standard.h"
#include "gfl/heap/heap.h"
#include "nitro/fs.h"

// A NARC starts with a header whose size is at offset 0xc. The blocks follow it: FATB, the start and end of each file
// in FIMG, then FNTB and FIMG. Each block starts with its magic and size
#define NARC_HEADER_SIZE_OFFSET 0xc
#define NARC_BLOCK_SIZE_OFFSET 4
#define NARC_FATB_ENTRIES_OFFSET 0xc
#define NARC_FIMG_DATA_OFFSET 8

// GEN5 PORT: HeartGold's NitroSDK has no memory files, and the ported code never reads an archive from memory
#define FS_CreateFileFromMemory(file, data, size) GFL_DebugAssertFail(sArcFileName, __LINE__, "archive in memory")

typedef struct {
    u32 size;
    u16 fileCount;
} NarcFATBHeader;

typedef struct {
    u32 start;
    u32 end;
} NarcFATBEntry;

struct ArcTool {
    FSFile file;
    u32 fimgOffset;
    u16 fatbOffset;
    u16 fileCount;
};

typedef struct {
    // The path of each archive, or the start and end of each in memory
    union {
        const char **paths;
        const NarcFATBEntry *ranges;
    } table;
    u32 count;
    BOOL inMemory;
} ArcSystem;

static void GFL_ArcSystemReadImpl(void *dest, u32 arcId, u32 fileId, u32 offset, u32 size);
static void *GFL_ArcSystemReadHeapNewImpl(u32 arcId, u32 fileId, HeapID heapId, u32 offset, u32 size);
static void GFL_ArcSystemInitArcHandle(FSFile *file, u32 arcId);
static u32 ArchiveMoveImageTop(FSFile *file, u32 fileId, u32 offset, u32 size);
static void GFL_ArcToolInit(ArcTool *handle);

static ArcSystem sArcSystem;

// The file name the allocators pass. The assert's strings of ArchiveMoveImageTop follow it: its file name, the empty
// string plus its padding, and its format, in one array whose leading four zero bytes are the name
static char sArcFileName[12] = "arc_tool.c";
static char sAssertNameAndFormat[48] = "\0\0\0\0ArchiveMoveImageTop fileCnt=%d, datID=%d";

void GFL_ArcSystemInit(const char **paths, u32 count) {
    sArcSystem.table.paths = paths;
    sArcSystem.count = count;
    sArcSystem.inMemory = FALSE;
}

static void GFL_ArcSystemReadImpl(void *dest, u32 arcId, u32 fileId, u32 offset, u32 size) {
    FSFile file;

    GFL_ArcSystemInitArcHandle(&file, arcId);
    size = ArchiveMoveImageTop(&file, fileId, offset, size);
    FS_ReadFile(&file, dest, size);
    FS_CloseFile(&file);
}

static void *GFL_ArcSystemReadHeapNewImpl(u32 arcId, u32 fileId, HeapID heapId, u32 offset, u32 size) {
    FSFile file;
    u32 dataSize;
    void *data;

    GFL_ArcSystemInitArcHandle(&file, arcId);
    dataSize = ArchiveMoveImageTop(&file, fileId, offset, size);
    data = GFL_HeapAllocate(heapId, dataSize, FALSE, sArcFileName, 187);
    FS_ReadFile(&file, data, dataSize);
    FS_CloseFile(&file);
    return data;
}

static void GFL_ArcSystemInitArcHandle(FSFile *file, u32 arcId) {
    FS_InitFile(file);
    if (!sArcSystem.inMemory) {
        // GEN5 PORT: through the shim's path lookup, which asserts for an archive the build didn't copy from Black 2
        // rather than opening a null path
        FS_OpenFile(file, GFL_ArcSystemGetResourcePath(arcId));
    } else {
        u32 size = sArcSystem.table.ranges[arcId].end;

        size -= sArcSystem.table.ranges[arcId].start;
        FS_CreateFileFromMemory(file, (void *)sArcSystem.table.ranges[arcId].start, size);
    }
}

// Seeks to the data of a file of an archive, at offset into it, and returns its size, or size if it is not 0.
// GEN5 PORT: C in place of pokebw2's assembly, which it keeps only to match Black 2's build.
static u32 ArchiveMoveImageTop(FSFile *file, u32 fileId, u32 offset, u32 size) {
    u32 headerSize = 0;
    NarcFATBHeader fatb;
    u32 fntbSize;
    u32 fntbOffset;
    u32 fimgOffset;
    NarcFATBEntry entry;

    FS_SeekFile(file, NARC_HEADER_SIZE_OFFSET, FS_SEEK_SET);
    FS_ReadFile(file, &headerSize, 2);
    FS_SeekFile(file, headerSize + NARC_BLOCK_SIZE_OFFSET, FS_SEEK_SET);
    FS_ReadFile(file, &fatb, 6);
    if (fileId >= fatb.fileCount) {
        GFL_DebugAssertFailEx(sAssertNameAndFormat, 0, sAssertNameAndFormat + 4, fatb.fileCount, fileId);
    }
    fntbOffset = headerSize + fatb.size;
    FS_SeekFile(file, fntbOffset + NARC_BLOCK_SIZE_OFFSET, FS_SEEK_SET);
    FS_ReadFile(file, &fntbSize, 4);
    fimgOffset = fntbOffset + fntbSize;
    FS_SeekFile(file, headerSize + NARC_FATB_ENTRIES_OFFSET + fileId * sizeof(NarcFATBEntry), FS_SEEK_SET);
    FS_ReadFile(file, &entry, sizeof(NarcFATBEntry));
    fimgOffset += NARC_FIMG_DATA_OFFSET;
    FS_SeekFile(file, fimgOffset + entry.start + offset, FS_SEEK_SET);
    if (size == 0) {
        size = entry.end - entry.start;
    }
    return size;
}

void GFL_ArcSystemRead(void *dest, u32 arcId, u32 fileId) {
    GFL_ArcSystemReadImpl(dest, arcId, fileId, 0, 0);
}

void *GFL_ArcSystemReadHeapNew(u32 arcId, u32 fileId, HeapID heapId) {
    return GFL_ArcSystemReadHeapNewImpl(arcId, fileId, heapId, 0, 0);
}

void GFL_ArcSystemReadRange(void *dest, u32 arcId, u32 fileId, u32 offset, u32 size) {
    GFL_ArcSystemReadImpl(dest, arcId, fileId, offset, size);
}

void *GFL_ArcSystemReadHeapNewRange(u32 arcId, u32 fileId, HeapID heapId, u32 offset, u32 size) {
    return GFL_ArcSystemReadHeapNewImpl(arcId, fileId, heapId, offset, size);
}

void *GFL_ArcSystemReadHeapNewDirect(const char *path, u32 fileId, HeapID heapId) {
    FSFile file;
    u32 size;
    void *data;

    FS_InitFile(&file);
    FS_OpenFile(&file, path);
    size = ArchiveMoveImageTop(&file, fileId, 0, 0);
    data = GFL_HeapAllocate(heapId, size, FALSE, sArcFileName, 386);
    FS_ReadFile(&file, data, size);
    FS_CloseFile(&file);
    return data;
}

u32 GFL_ArcSystemGetDataMax(u32 arcId) {
    FSFile file;
    u32 value = 0;
    NarcFATBHeader fatb;

    GFL_ArcSystemInitArcHandle(&file, arcId);
    FS_SeekFile(&file, NARC_HEADER_SIZE_OFFSET, FS_SEEK_SET);
    FS_ReadFile(&file, &value, 2);
    FS_SeekFile(&file, value + NARC_BLOCK_SIZE_OFFSET, FS_SEEK_SET);
    FS_ReadFile(&file, &fatb, 6);
    FS_CloseFile(&file);
    return fatb.fileCount;
}

u32 GFL_ArcSystemGetDataLength(u32 arcId, u32 fileId) {
    FSFile file;
    u32 size;

    GFL_ArcSystemInitArcHandle(&file, arcId);
    size = ArchiveMoveImageTop(&file, fileId, 0, 0);
    FS_CloseFile(&file);
    return size;
}

ArcTool *GFL_ArcSystemCreateFileHandle(u32 arcId, HeapID heapId) {
    ArcTool *handle = GFL_HeapAllocate(heapId, sizeof(ArcTool), FALSE, sArcFileName, 521);

    GFL_ArcSystemInitArcHandle(&handle->file, arcId);
    GFL_ArcToolInit(handle);
    return handle;
}

ArcTool *GFL_ArcSystemCreateMemoryHandle(void *data, u32 size, HeapID heapId) {
    ArcTool *handle = GFL_HeapAllocate(heapId, sizeof(ArcTool), FALSE, sArcFileName, 543);

    FS_InitFile(&handle->file);
    FS_CreateFileFromMemory(&handle->file, data, size);
    GFL_ArcToolInit(handle);
    return handle;
}

static void GFL_ArcToolInit(ArcTool *handle) {
    u32 fntbSize;
    NarcFATBHeader fatb;
    u32 fntbOffset;

    handle->fatbOffset = 0;
    FS_SeekFile(&handle->file, NARC_HEADER_SIZE_OFFSET, FS_SEEK_SET);
    FS_ReadFile(&handle->file, &handle->fatbOffset, 2);
    FS_SeekFile(&handle->file, handle->fatbOffset + NARC_BLOCK_SIZE_OFFSET, FS_SEEK_SET);
    FS_ReadFile(&handle->file, &fatb, 6);
    handle->fileCount = fatb.fileCount;
    fntbOffset = handle->fatbOffset + fatb.size;
    FS_SeekFile(&handle->file, fntbOffset + NARC_BLOCK_SIZE_OFFSET, FS_SEEK_SET);
    FS_ReadFile(&handle->file, &fntbSize, 4);
    handle->fimgOffset = fntbOffset + fntbSize;
}

void GFL_ArcToolFree(ArcTool *handle) {
    FS_CloseFile(&handle->file);
    GFL_HeapFree(handle);
}

void *GFL_ArcToolReadHeapNew(ArcTool *handle, u32 fileId, HeapID heapId) {
    NarcFATBEntry entry;
    void *data;

    if (!(handle->fileCount > fileId)) {
        GFL_DebugAssertFailEx(sAssertNameAndFormat, 0, "DatCount=%d, DatID=%d", handle->fileCount, fileId);
    }
    FS_SeekFile(&handle->file, handle->fatbOffset + NARC_FATB_ENTRIES_OFFSET + fileId * sizeof(NarcFATBEntry),
                FS_SEEK_SET);
    FS_ReadFile(&handle->file, &entry, sizeof(NarcFATBEntry));
    FS_SeekFile(&handle->file, handle->fimgOffset + NARC_FIMG_DATA_OFFSET + entry.start, FS_SEEK_SET);
    data = GFL_HeapAllocate(heapId, entry.end - entry.start, FALSE, sArcFileName, 619);
    if (data != NULL) {
        FS_ReadFile(&handle->file, data, entry.end - entry.start);
    }
    return data;
}

void GFL_ArcToolRead(ArcTool *handle, u32 fileId, void *dest) {
    NarcFATBEntry entry;

    if (!(handle->fileCount > fileId)) {
        GFL_DebugAssertFailEx(sAssertNameAndFormat, 0, "DatCount=%d, DatID=%d", handle->fileCount, fileId);
    }
    FS_SeekFile(&handle->file, handle->fatbOffset + NARC_FATB_ENTRIES_OFFSET + fileId * sizeof(NarcFATBEntry),
                FS_SEEK_SET);
    FS_ReadFile(&handle->file, &entry, sizeof(NarcFATBEntry));
    FS_SeekFile(&handle->file, handle->fimgOffset + NARC_FIMG_DATA_OFFSET + entry.start, FS_SEEK_SET);
    FS_ReadFile(&handle->file, dest, entry.end - entry.start);
}

u32 GFL_ArcToolGetDataLength(ArcTool *handle, u32 fileId) {
    NarcFATBEntry entry;

    if (!(handle->fileCount > fileId)) {
        GFL_DebugAssertFailEx(sAssertNameAndFormat, 0, "DatCount=%d, DatID=%d", handle->fileCount, fileId);
    }
    FS_SeekFile(&handle->file, handle->fatbOffset + NARC_FATB_ENTRIES_OFFSET + fileId * sizeof(NarcFATBEntry),
                FS_SEEK_SET);
    FS_ReadFile(&handle->file, &entry, sizeof(NarcFATBEntry));
    return entry.end - entry.start;
}

void GFL_ArcToolReadRange(ArcTool *handle, u32 fileId, u32 offset, u32 size, void *dest) {
    u32 start;

    if (!(handle->fileCount > fileId)) {
        GFL_DebugAssertFailEx(sAssertNameAndFormat, 0, "DatCount=%d, DatID=%d", handle->fileCount, fileId);
    }
    FS_SeekFile(&handle->file, handle->fatbOffset + NARC_FATB_ENTRIES_OFFSET + fileId * sizeof(NarcFATBEntry),
                FS_SEEK_SET);
    FS_ReadFile(&handle->file, &start, 4);
    FS_SeekFile(&handle->file, offset + (handle->fimgOffset + NARC_FIMG_DATA_OFFSET + start), FS_SEEK_SET);
    FS_ReadFile(&handle->file, dest, size);
}

void GFL_ArcToolCopyDataOffset(ArcTool *handle, u32 fileId, u32 *offset) {
    u32 start;

    if (!(handle->fileCount > fileId)) {
        GFL_DebugAssertFailEx(sAssertNameAndFormat, 0, "DatCount=%d, DatID=%d", handle->fileCount, fileId);
    }
    FS_SeekFile(&handle->file, handle->fatbOffset + NARC_FATB_ENTRIES_OFFSET + fileId * sizeof(NarcFATBEntry),
                FS_SEEK_SET);
    FS_ReadFile(&handle->file, &start, 4);
    *offset = handle->fimgOffset + NARC_FIMG_DATA_OFFSET + start;
}

u32 GFL_ArcToolGetDataOffset(ArcTool *handle, u32 fileId) {
    u32 start;

    if (!(handle->fileCount > fileId)) {
        GFL_DebugAssertFailEx(sAssertNameAndFormat, 0, "DatCount=%d, DatID=%d", handle->fileCount, fileId);
    }
    FS_SeekFile(&handle->file, handle->fatbOffset + NARC_FATB_ENTRIES_OFFSET + fileId * sizeof(NarcFATBEntry),
                FS_SEEK_SET);
    FS_ReadFile(&handle->file, &start, 4);
    return handle->fimgOffset + NARC_FIMG_DATA_OFFSET + start;
}

void GFL_ArcToolReadRaw(ArcTool *handle, u32 size, void *dest) {
    FS_ReadFile(&handle->file, dest, size);
}

void GFL_ArcToolSeek(ArcTool *handle, u32 offset) {
    FS_SeekFile(&handle->file, offset, FS_SEEK_SET);
}

u32 GFL_ArcToolGetDataMax(ArcTool *handle) {
    return handle->fileCount;
}
