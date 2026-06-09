#!/bin/bash
# redos-audit: базовый аудит безопасности РЕД ОС

BASE_DIR="$(cd "$(dirname "$0")" && pwd)"
MODULES_DIR="$BASE_DIR/modules"
REPORT_DIR="$BASE_DIR/reports"
LOG_DIR="$BASE_DIR/logs"

mkdir -p "$REPORT_DIR" "$LOG_DIR"

REPORT_JSON="$REPORT_DIR/report.json"
REPORT_TXT="$REPORT_DIR/report.txt"
LOG_FILE="$LOG_DIR/audit.log"

PASS_COUNT=0
FAIL_COUNT=0
WARN_COUNT=0
RISK_SCORE=0
RESULTS=()

GREEN="\033[0;32m"
RED="\033[0;31m"
YELLOW="\033[1;33m"
NC="\033[0m"

log_msg() {
    echo "[$(date '+%F %T')] $1" >> "$LOG_FILE"
}

add_result() {
    local status="$1"
    local category="$2"
    local check="$3"
    local message="$4"
    local risk="$5"

    RESULTS+=("$status|$category|$check|$message|$risk")

    case "$status" in
        PASS)
            PASS_COUNT=$((PASS_COUNT+1))
            echo -e "${GREEN}[PASS]${NC} [$category] $check — $message"
            ;;
        FAIL)
            FAIL_COUNT=$((FAIL_COUNT+1))
            RISK_SCORE=$((RISK_SCORE+risk))
            echo -e "${RED}[FAIL]${NC} [$category] $check — $message"
            ;;
        WARN)
            WARN_COUNT=$((WARN_COUNT+1))
            RISK_SCORE=$((RISK_SCORE+risk))
            echo -e "${YELLOW}[WARN]${NC} [$category] $check — $message"
            ;;
    esac

    log_msg "$status | $category | $check | $message | risk=$risk"
}

risk_level() {
    if [ "$RISK_SCORE" -ge 30 ]; then
        echo "Высокий"
    elif [ "$RISK_SCORE" -ge 10 ]; then
        echo "Средний"
    else
        echo "Низкий"
    fi
}

run_module() {
    local module="$1"
    if [ -f "$MODULES_DIR/$module" ]; then
        source "$MODULES_DIR/$module"
    else
        add_result "WARN" "Система" "$module" "Модуль не найден" 2
    fi
}

generate_txt_report() {
    {
        echo "ОТЧЁТ REDOS-AUDIT"
        echo "Дата: $(date '+%F %T')"
        echo "Хост: $(hostname)"
        echo "Пользователь: $(whoami)"
        echo "----------------------------------------"
        for item in "${RESULTS[@]}"; do
            IFS='|' read -r status category check message risk <<< "$item"
            echo "[$status] [$category] $check — $message"
        done
        echo "----------------------------------------"
        echo "PASS: $PASS_COUNT"
        echo "FAIL: $FAIL_COUNT"
        echo "WARN: $WARN_COUNT"
        echo "Risk score: $RISK_SCORE"
        echo "Risk level: $(risk_level)"
    } > "$REPORT_TXT"
}

generate_json_report() {
    python3 "$BASE_DIR/report_generator.py" "$REPORT_JSON" "$(hostname)" "$PASS_COUNT" "$FAIL_COUNT" "$WARN_COUNT" "$RISK_SCORE" "$(risk_level)" "${RESULTS[@]}" 2>/dev/null

    if [ $? -ne 0 ]; then
        add_result "WARN" "Отчёт" "JSON" "Не удалось сформировать JSON-отчёт. Проверьте наличие python3" 2
    fi
}

full_audit() {
    log_msg "Запуск полного аудита"
    run_module "check_ssh.sh"
    run_module "check_pam.sh"
    run_module "check_selinux.sh"
    run_module "check_auditd.sh"
    run_module "check_permissions.sh"
    run_module "check_services.sh"
    run_module "check_crypto.sh"
    generate_txt_report
    generate_json_report

    echo
    echo "Итог:"
    echo "PASS: $PASS_COUNT | FAIL: $FAIL_COUNT | WARN: $WARN_COUNT"
    echo "Risk score: $RISK_SCORE"
    echo "Risk level: $(risk_level)"
    echo "Отчёты сохранены в каталог: $REPORT_DIR"
}

menu() {
    while true; do
        echo
        echo "redos-audit"
        echo "1 — Полный аудит"
        echo "2 — Проверка SSH"
        echo "3 — Проверка PAM"
        echo "4 — Проверка SELinux"
        echo "5 — Проверка auditd"
        echo "6 — Проверка прав доступа"
        echo "7 — Проверка служб"
        echo "8 — Проверка криптополитик"
        echo "9 — Выход"
        read -rp "Выберите пункт: " choice

        case "$choice" in
            1) full_audit ;;
            2) run_module "check_ssh.sh" ;;
            3) run_module "check_pam.sh" ;;
            4) run_module "check_selinux.sh" ;;
            5) run_module "check_auditd.sh" ;;
            6) run_module "check_permissions.sh" ;;
            7) run_module "check_services.sh" ;;
            8) run_module "check_crypto.sh" ;;
            9) exit 0 ;;
            *) echo "Неверный пункт меню" ;;
        esac
    done
}

if [ "$1" = "--auto" ]; then
    full_audit
else
    menu
fi
