// Black 2's message archives (gfl/text/text_message_data.h). The battle's text, and the print system it goes
// through, are stage 3 (docs/bw2_battle_port): until then nothing loads a message, and these stop the game if
// anything does.
#include "types.h"
#include "gfl/gfl_gf_standard.h"
#include "gfl/text/text_message_data.h"

MessageData *GFL_MessageSystemLoadData(BOOL preload, u16 arcId, u16 fileId, HeapID heapId) {
    GFL_DebugAssertFail("gfl_message.c", __LINE__, "messages are stage 3");
    return NULL;
}

void GFL_MessageDataFree(MessageData *messageData) {
}

void GFL_MessageDataLoadStringBuffer(MessageData *messageData, u32 messageId, StringBuf *stringBuffer) {
    GFL_DebugAssertFail("gfl_message.c", __LINE__, "messages are stage 3");
}

StringBuf *GFL_MessageDataLoadStringBufferNew(MessageData *messageData, u32 messageId) {
    GFL_DebugAssertFail("gfl_message.c", __LINE__, "messages are stage 3");
    return NULL;
}
