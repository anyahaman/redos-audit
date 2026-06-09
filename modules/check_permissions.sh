# Проверка прав доступа к критическим файлам

check_perm() {
    local file="$1"
    local expected="$2"
    local category="Права"

    if [ ! -e "$file" ]; then
        add_result "WARN" "$category" "$file" "Файл не найден" 2
        return
    fi

    actual=$(stat -c "%a" "$file")
    owner=$(stat -c "%U" "$file")

    if [ "$actual" = "$expected" ] && [ "$owner" = "root" ]; then
        add_result "PASS" "$category" "$file" "Права $actual, владелец root" 0
    else
        add_result "FAIL" "$category" "$file" "Права $actual вместо $expected, владелец $owner" 5
    fi
}

check_perm "/etc/passwd" "644"
check_perm "/etc/sudoers" "440"
check_perm "/etc/ssh/sshd_config" "600"

if [ -e /etc/shadow ]; then
    shadow_perm=$(stat -c "%a" /etc/shadow)
    shadow_owner=$(stat -c "%U" /etc/shadow)
    if { [ "$shadow_perm" = "000" ] || [ "$shadow_perm" = "600" ] || [ "$shadow_perm" = "640" ]; } && [ "$shadow_owner" = "root" ]; then
        add_result "PASS" "Права" "/etc/shadow" "Права $shadow_perm, владелец root" 0
    else
        add_result "FAIL" "Права" "/etc/shadow" "Небезопасные права: $shadow_perm, владелец $shadow_owner" 10
    fi
fi

tmp_perm=$(stat -c "%a" /tmp 2>/dev/null)
if [[ "$tmp_perm" == 1* ]] || [[ "$tmp_perm" == 17* ]]; then
    add_result "PASS" "Права" "/tmp sticky bit" "Sticky bit установлен" 0
else
    add_result "FAIL" "Права" "/tmp sticky bit" "Sticky bit не установлен" 5
fi
