# Проверка криптографических политик

if command -v update-crypto-policies >/dev/null 2>&1; then
    policy=$(update-crypto-policies --show 2>/dev/null)
    case "$policy" in
        DEFAULT|FUTURE)
            add_result "PASS" "Криптополитики" "Текущая политика" "Используется политика $policy" 0
            ;;
        LEGACY)
            add_result "FAIL" "Криптополитики" "Текущая политика" "Используется устаревшая политика LEGACY" 10
            ;;
        *)
            add_result "WARN" "Криптополитики" "Текущая политика" "Неизвестная политика: $policy" 2
            ;;
    esac
else
    add_result "WARN" "Криптополитики" "update-crypto-policies" "Утилита недоступна" 2
fi
