# Проверка активных служб

danger_services=("telnet" "vsftpd" "rsh" "rexec" "rlogin")

for service in "${danger_services[@]}"; do
    if systemctl is-active --quiet "$service" 2>/dev/null; then
        add_result "FAIL" "Службы" "$service" "Потенциально небезопасная служба активна" 10
    else
        add_result "PASS" "Службы" "$service" "Служба не активна" 0
    fi
done

if command -v ss >/dev/null 2>&1; then
    open_ports=$(ss -tuln | awk 'NR>1 {print $5}' | sed 's/.*://' | sort -u | tr '\n' ' ')
    add_result "WARN" "Службы" "Открытые порты" "Обнаружены порты: $open_ports" 2
else
    add_result "WARN" "Службы" "ss" "Команда ss недоступна" 2
fi

if systemctl is-active --quiet firewalld 2>/dev/null || systemctl is-active --quiet nftables 2>/dev/null; then
    add_result "PASS" "Службы" "Межсетевой экран" "firewalld или nftables активен" 0
else
    add_result "WARN" "Службы" "Межсетевой экран" "Не обнаружен активный firewalld или nftables" 2
fi
