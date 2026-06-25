#!/bin/bash
# secure_process.sh - Defensive FFmpeg Wrapper v2 (With Audit Logging)

INPUT_FILE=$1
MAX_SIZE=5000000
LOG_FILE="logs/security_audit.log"
START_TIME=$(date +%s)
TIMESTAMP=$(date +"%Y-%m-%d %H:%M:%S")

echo "--- Initiating Secure Media Pipeline ---"

# 1. Check if the user provided a file
if [ -z "$INPUT_FILE" ] || [ ! -f "input/$INPUT_FILE" ]; then
    echo "[-] Error: File not found in the input/ folder."
    exit 1
fi

FILE_HASH=$(sha256sum "input/$INPUT_FILE" | awk '{print $1}')
FILE_SIZE=$(stat -c%s "input/$INPUT_FILE")
echo "[+] Analyzing: $INPUT_FILE (Size: $FILE_SIZE bytes)"

# 2. Check File Size Constraint
if [ "$FILE_SIZE" -gt "$MAX_SIZE" ]; then
    echo "[-] Error: File exceeds limit. Rejected."
    echo "$TIMESTAMP | WARNING | REJECTED_SIZE | $INPUT_FILE | Size: $FILE_SIZE" >> $LOG_FILE
    exit 1
fi

# 3. Deep Inspection Validation
ffprobe -v error -show_format "input/$INPUT_FILE" > /dev/null 2>&1
if [ $? -ne 0 ]; then
    echo "[-] Error: Malformed data detected. Rejected."
    echo "$TIMESTAMP | ALERT | REJECTED_MALFORMED | $INPUT_FILE | Hash: $FILE_HASH" >> $LOG_FILE
    exit 1
fi

# 4. Hand off to the Sandbox
echo "[*] Handing off to Docker Sandbox..."
sudo docker run --rm --network none --cpus="0.5" --memory="100m" \
  -v $(pwd)/input:/input:ro -v $(pwd)/output:/output:rw \
  jrottenberg/ffmpeg:4.4-alpine \
  -loglevel warning -y -i "/input/$INPUT_FILE" -vframes 1 "/output/secure_$INPUT_FILE.png"

# Capture the exit code of Docker (0 means success, anything else is a crash)
EXIT_CODE=$?
END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))

# 5. Write the final log
if [ $EXIT_CODE -eq 0 ]; then
    echo "[+] Processing complete. Sandbox destroyed."
    echo "$TIMESTAMP | INFO | SUCCESS | $INPUT_FILE | Hash: $FILE_HASH | Time: ${DURATION}s" >> $LOG_FILE
else
    echo "[-] Error: Sandbox execution failed or crashed."
    echo "$TIMESTAMP | ERROR | SANDBOX_CRASH | $INPUT_FILE | Hash: $FILE_HASH | Code: $EXIT_CODE" >> $LOG_FILE
fi
