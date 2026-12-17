#!/bin/bash

recursive=0
extention=""

while getopts ":re:" opt; do
    case $opt in
        r) recursive=1 ;;
        e) extention="${OPTARG#.}" ;;
        \?) echo "Невідома опція: -$OPTARG"; exit 1 ;;
        :) echo "Опція -$OPTARG потребує значення"; exit 1 ;;
    esac
done

shift $((OPTIND - 1))



CONFIG_FILE="/etc/count-files.conf"
DEFAULT_DIR="/etc"

if [ -f "$CONFIG_FILE" ]; then
    source "$CONFIG_FILE"
fi

TARGET_DIR="${1:-${TARGET_DIR:-$DEFAULT_DIR}}"



if [ ! -d "$TARGET_DIR" ]; then
    echo "Помилка: директорія $TARGET_DIR не існує"
    exit 1
fi

find_args=("$TARGET_DIR")

if [ "$recursive" -eq 0 ]; then
    find_args+=(-maxdepth 1)
fi

find_args+=(-type f)

if [ -n "$extention" ]; then
    find_args+=(-name "*.${extention}")
fi

file_count=$(find "${find_args[@]}" -printf '.' 2>/dev/null | wc -c)

total_bytes=$(find "${find_args[@]}" -printf '%s\n' 2>/dev/null | awk '{s += $1} END {print s+0}')

echo "Директорія: $TARGET_DIR"
echo "Рекурсивно: $recursive"
echo "Розширення: ${extention:-будь-яке}"
echo "Кількість файлів: $file_count"
echo "Загальний розмір: $total_bytes байт"

exit 0
