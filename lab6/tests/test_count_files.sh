#!/bin/bash

SCRIPT="${1:-$(dirname "$0")/../count_files.sh}"
passed=0
failed=0

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

mkdir -p "$tmp/sub" "$tmp/empty dir"
printf 'hello' > "$tmp/a.txt"
printf '12345678' > "$tmp/b.txt"
printf 'echo' > "$tmp/c.sh"
printf 'abc' > "$tmp/sub/d.txt"
ln -s a.txt "$tmp/link.txt"

check() {
    local name="$1" expected="$2"
    shift 2
    local output
    output=$(bash "$SCRIPT" "$@" 2>&1)
    if grep -qxF "$expected" <<< "$output"; then
        echo "PASS: $name"
        passed=$((passed + 1))
    else
        echo "FAIL: $name (очікувалось: '$expected')"
        echo "$output"
        failed=$((failed + 1))
    fi
}

check_fails() {
    local name="$1"
    shift
    if bash "$SCRIPT" "$@" > /dev/null 2>&1; then
        echo "FAIL: $name (очікувався код виходу не 0)"
        failed=$((failed + 1))
    else
        echo "PASS: $name"
        passed=$((passed + 1))
    fi
}

check "файли без підкаталогів і посилань" "Кількість файлів: 3" "$tmp"
check "розмір без опцій"                 "Загальний розмір: 17 байт" "$tmp"
check "рекурсивно (-r)"                  "Кількість файлів: 4" -r "$tmp"
check "розмір рекурсивно (-r)"           "Загальний розмір: 20 байт" -r "$tmp"
check "розширення (-e txt)"              "Кількість файлів: 2" -e txt "$tmp"
check "розширення з крапкою (-e .txt)"   "Кількість файлів: 2" -e .txt "$tmp"
check "рекурсивно з розширенням"         "Кількість файлів: 3" -r -e txt "$tmp"
check "немає файлів з розширенням"       "Кількість файлів: 0" -e md "$tmp"
check "порожня директорія з пробілом"    "Кількість файлів: 0" "$tmp/empty dir"
check_fails "неіснуюча директорія"       "$tmp/no-such-dir"
check_fails "невідома опція"             -x "$tmp"
check_fails "опція -e без значення"      -e

echo "Пройдено: $passed, не пройдено: $failed"
[ "$failed" -eq 0 ]
