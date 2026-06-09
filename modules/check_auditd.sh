# Проверка auditd

if systemctl is-active --quiet auditd; then
    add_result "PASS" "auditd" "Состояние службы" "auditd активен" 0
else
    add_result "FAIL" "auditd" "Состояние службы" "auditd не активен" 10
fi

if systemctl is-enabled --quiet auditd 2>/dev/null; then
    add_result "PASS" "auditd" "Автозапуск" "auditd включён в автозагрузку" 0
else
    add_result "WARN" "auditd" "Автозапуск" "auditd не включён в автозагрузку" 2
fi

RULES_DIR="/etc/audit/rules.d"
if [ -d "$RULES_DIR" ]; then
    for file in /etc/passwd /etc/shadow /etc/sudoers /etc/ssh/sshd_config; do
        if grep -R "$file" "$RULES_DIR"/*.rules >/dev/null 2>&1; then
            add_result "PASS" "auditd" "Контроль $file" "Правило аудита найдено" 0
        else
            add_result "WARN" "auditd" "Контроль $file" "Правило аудита не найдено" 2
        fi
    done
else
    add_result "WARN" "auditd" "rules.d" "Каталог правил аудита не найден" 2
fi
