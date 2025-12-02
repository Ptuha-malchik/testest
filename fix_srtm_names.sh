#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="${1:-.}"

echo "Работаю в корне: $ROOT_DIR"
echo

########################################
# 1. Переименование папок (через tmp)
########################################

echo "=== Исправляю имена папок верхнего уровня ==="

find "$ROOT_DIR" -mindepth 1 -maxdepth 1 -type d | while read -r dir; do
    base="$(basename "$dir")"

    first_char="${base:0:1}"
    rest="${base:1}"
    new_base="$(tr '[:lower:]' '[:upper:]' <<<"$first_char")$rest"

    if [[ "$base" == "$new_base" ]]; then
        continue
    fi

    tmp="${dir}_TMP_RENAME_$$"
    final="$(dirname "$dir")/$new_base"

    echo "mv '$dir' '$tmp'"
    mv "$dir" "$tmp"

    echo "mv '$tmp' '$final'"
    mv "$tmp" "$final"
done

echo

########################################
# 2. Переименование файлов (также через tmp)
########################################

echo "=== Исправляю имена файлов рекурсивно ==="

find "$ROOT_DIR" -type f | while read -r file; do
    dir="$(dirname "$file")"
    base="$(basename "$file")"

    prefix="${base%%.*}"
    suffix="${base#"$prefix"}"
    new_prefix="$(echo "$prefix" | tr '[:lower:]' '[:upper:]')"

    new_base="${new_prefix}${suffix}"

    if [[ "$base" == "$new_base" ]]; then
        continue
    fi

    tmp="${file}_TMP_RENAME_$$"
    final="$dir/$new_base"

    echo "mv '$file' '$tmp'"
    mv "$file" "$tmp"

    echo "mv '$tmp' '$final'"
    mv "$tmp" "$final"
done

echo
echo "Готово."
