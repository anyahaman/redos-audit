# Проверка PAM и парольной политики

PWQUALITY="/etc/security/pwquality.conf"
LOGIN_DEFS="/etc/login.defs"
SYSTEM_AUTH="/etc/pam.d/system-auth"

if [ -f "$PWQUALITY" ]; then
    minlen=$(grep -Ei "^\s*minlen\s*=" "$PWQUALITY" | awk -F= '{gsub(/ /,"",$2); print $2}' | tail -n1)
    if [ -n "$minlen" ] && [ "$minlen" -ge 8 ]; then
        add_result "PASS" "PAM" "minlen" "Минимальная длина пароля: $minlen" 0
    else
        add_result "FAIL" "PAM" "minlen" "Минимальная длина пароля не задана или меньше 8" 5
    fi
else
    add_result "WARN" "PAM" "pwquality.conf" "Файл $PWQUALITY не найден" 2
fi

if [ -f "$SYSTEM_AUTH" ] && grep -q "pam_faillock.so" "$SYSTEM_AUTH"; then
    add_result "PASS" "PAM" "pam_faillock" "Блокировка после неудачных попыток настроена" 0
else
    add_result "WARN" "PAM" "pam_faillock" "Модуль pam_faillock.so не найден в system-auth" 2
fi

if [ -f "$LOGIN_DEFS" ]; then
    pass_max=$(grep -E "^\s*PASS_MAX_DAYS" "$LOGIN_DEFS" | awk '{print $2}' | tail -n1)
    if [ -n "$pass_max" ] && [ "$pass_max" -le 90 ]; then
        add_result "PASS" "PAM" "PASS_MAX_DAYS" "Срок действия пароля: $pass_max дней" 0
    else
        add_result "FAIL" "PAM" "PASS_MAX_DAYS" "Срок действия пароля больше 90 дней или не задан" 5
    fi

    pass_warn=$(grep -E "^\s*PASS_WARN_AGE" "$LOGIN_DEFS" | awk '{print $2}' | tail -n1)
    if [ -n "$pass_warn" ] && [ "$pass_warn" -ge 7 ]; then
        add_result "PASS" "PAM" "PASS_WARN_AGE" "Предупреждение о смене пароля: $pass_warn дней" 0
    else
        add_result "WARN" "PAM" "PASS_WARN_AGE" "Предупреждение о смене пароля меньше 7 дней или не задано" 2
    fi
else
    add_result "WARN" "PAM" "login.defs" "Файл $LOGIN_DEFS не найден" 2
fi
