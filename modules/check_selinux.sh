# Проверка SELinux

if command -v getenforce >/dev/null 2>&1; then
    mode=$(getenforce)
    if [ "$mode" = "Enforcing" ]; then
        add_result "PASS" "SELinux" "Текущий режим" "SELinux работает в режиме Enforcing" 0
    elif [ "$mode" = "Permissive" ]; then
        add_result "FAIL" "SELinux" "Текущий режим" "SELinux работает в режиме Permissive" 10
    else
        add_result "FAIL" "SELinux" "Текущий режим" "SELinux отключён" 10
    fi
else
    add_result "WARN" "SELinux" "getenforce" "Команда getenforce недоступна" 2
fi

if [ -f /etc/selinux/config ]; then
    cfg=$(grep -E "^\s*SELINUX=" /etc/selinux/config | awk -F= '{print tolower($2)}' | tail -n1)
    if [ "$cfg" = "enforcing" ]; then
        add_result "PASS" "SELinux" "Конфигурация" "В конфигурации задан enforcing" 0
    else
        add_result "FAIL" "SELinux" "Конфигурация" "В конфигурации задано: $cfg" 5
    fi
else
    add_result "WARN" "SELinux" "config" "Файл /etc/selinux/config не найден" 2
fi
