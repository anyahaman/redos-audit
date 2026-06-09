# Проверка SSH

SSHD_CONFIG="/etc/ssh/sshd_config"

if [ ! -f "$SSHD_CONFIG" ]; then
    add_result "WARN" "SSH" "Файл конфигурации" "$SSHD_CONFIG не найден" 2
else
    permit_root=$(grep -Ei "^\s*PermitRootLogin\s+" "$SSHD_CONFIG" | awk '{print tolower($2)}' | tail -n1)
    [ -z "$permit_root" ] && permit_root="default"

    if [ "$permit_root" = "no" ]; then
        add_result "PASS" "SSH" "PermitRootLogin" "Удалённый вход root запрещён" 0
    else
        add_result "FAIL" "SSH" "PermitRootLogin" "Удалённый вход root не запрещён: $permit_root" 10
    fi

    empty_pass=$(grep -Ei "^\s*PermitEmptyPasswords\s+" "$SSHD_CONFIG" | awk '{print tolower($2)}' | tail -n1)
    [ -z "$empty_pass" ] && empty_pass="default"

    if [ "$empty_pass" = "no" ] || [ "$empty_pass" = "default" ]; then
        add_result "PASS" "SSH" "PermitEmptyPasswords" "Пустые пароли запрещены" 0
    else
        add_result "FAIL" "SSH" "PermitEmptyPasswords" "Разрешены пустые пароли" 10
    fi

    max_auth=$(grep -Ei "^\s*MaxAuthTries\s+" "$SSHD_CONFIG" | awk '{print $2}' | tail -n1)
    if [ -z "$max_auth" ]; then
        add_result "WARN" "SSH" "MaxAuthTries" "Параметр не задан явно" 2
    elif [ "$max_auth" -le 5 ]; then
        add_result "PASS" "SSH" "MaxAuthTries" "Количество попыток входа ограничено: $max_auth" 0
    else
        add_result "FAIL" "SSH" "MaxAuthTries" "Слишком много попыток входа: $max_auth" 5
    fi
fi
