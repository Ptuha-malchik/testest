#!/usr/bin/env bash
set -euo pipefail

# Использование:
#   ./fix_srtm_names.sh /var/www/html/srtm
#
# Если путь не передан — считаем корнем текущую директорию.

ROOT_DIR="${1:-.}"

echo "Работаю в корне: $ROOT_DIR"
echo

########################################
# 1. Приводим папки верхнего уровня к виду:
#    первая буква заглавная, остальное как было
########################################

echo "=== Исправляю имена папок верхнего уровня ==="

# Только директории первого уровня внутри ROOT_DIR
find "$ROOT_DIR" -mindepth 1 -maxdepth 1 -type d | while read -r dir; do
    base="$(basename "$dir")"
    # Первая буква заглавная, остальное без изменений
    first_char="${base:0:1}"
    rest="${base:1}"
    new_base="$(tr '[:lower:]' '[:upper:]' <<<"$first_char")$rest"

    if [[ "$base" == "$new_base" ]]; then
        continue
    fi

    new_path="$(dirname "$dir")/$new_base"

    if [[ -e "$new_path" && "$new_path" != "$dir" ]]; then
        echo "!! Пропускаю '$dir' → '$new_path' (цель уже существует)"
        continue
    fi

    echo "mv '$dir' '$new_path'"
    mv "$dir" "$new_path"
done

echo
########################################
# 2. Приводим файлы к виду:
#    ЧАСТЬ_ДО_ПЕРВОЙ_ТОЧКИ — В ВЕРХНЕМ РЕГИСТРЕ,
#    расширение (всё после первой точки) не трогаем.
#
#    n09e004.hgt.zip → N09E004.hgt.zip
#    Имя до точки может быть любым, мы просто upper-каем
########################################

echo "=== Исправляю имена файлов рекурсивно ==="

find "$ROOT_DIR" -type f | while read -r file; do
    dir="$(dirname "$file")"
    base="$(basename "$file")"

    # prefix — всё до первой точки (если её нет, то всё имя)
    prefix="${base%%.*}"
    suffix="${base#"$prefix"}"   # всё после prefix (включая точку, если она была)

    # Преобразуем только prefix в upper-case
    new_prefix="$(echo "$prefix" | tr '[:lower:]' '[:upper:]')"
    new_base="${new_prefix}${suffix}"

    if [[ "$base" == "$new_base" ]]; then
        continue
    fi

    new_path="$dir/$new_base"

    if [[ -e "$new_path" && "$new_path" != "$file" ]]; then
        echo "!! Пропускаю '$file' → '$new_path' (цель уже существует)"
        continue
    fi

    echo "mv '$file' '$new_path'"
    mv "$file" "$new_path"
done

echo
echo "Готово."
