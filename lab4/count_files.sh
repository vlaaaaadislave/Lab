#!/bin/bash

TARGET_DIR="/mnt/c/Users/vladn/Documents"

if [ ! -d "$TARGET_DIR" ]; then
    echo "Помилка: директорія $TARGET_DIR не існує"
    exit 1
fi

file_count=0

file_count=$(find "$TARGET_DIR" -maxdepth 1 -type f | wc -l)

echo "Кількість звичайних файлів: $file_count"

exit 0
