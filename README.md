# redos-audit

Учебный пакет Bash/Python-скриптов для базового аудита безопасности РЕД ОС.

## Запуск

```bash
chmod +x redos-audit.sh
sudo ./redos-audit.sh --auto
```

Интерактивный режим:

```bash
sudo ./redos-audit.sh
```

## Проверки

- SSH
- PAM и парольная политика
- SELinux
- auditd
- права доступа к системным файлам
- активные службы
- криптографические политики

## Отчёты

После запуска отчёты сохраняются в каталог `reports/`:

- `report.txt`
- `report.json`
