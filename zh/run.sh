#!/data/data/com.termux/files/usr/bin/bash

MEMOS_BIN="./memos"
MEMOGRAM_BIN="./memogram"
MEMOS_PORT=8081
MEMOS_DATA=""
MEMOS_LOG="memos.log"
MEMOGRAM_LOG="memogram.log"

echo "[启动 memos...]"
nohup $MEMOS_BIN --port $MEMOS_PORT $MEMOS_DATA > $MEMOS_LOG 2>&1 &
echo "memos PID: $!   日志: $MEMOS_LOG"
echo ""

echo "[启动 memogram (proot 模式)...]"
nohup proot \
  -b $PREFIX/etc/resolv.conf:/etc/resolv.conf \
  -b $PREFIX/etc/tls:/etc/ssl \
  $MEMOGRAM_BIN > $MEMOGRAM_LOG 2>&1 &
echo "memogram PID: $!   日志: $MEMOGRAM_LOG"

echo ""
echo "[全部启动完成]"
echo "memos: http://127.0.0.1:$MEMOS_PORT"
echo "查看日志: tail -f $MEMOS_LOG   或   tail -f $MEMOGRAM_LOG"
echo "停止: killall memos memogram   或用 PID kill"
