# Бази даних — Практичні роботи

Репозиторій містить SQL-скрипти та скріншоти результатів для практичних робіт з дисципліни «Бази даних».

**Предметна область:** Видавнича компанія (Publishing)

---

## Структура репозиторію

```
├── tema3-er-diagram/           # Тема 3: ER-діаграма
│   ├── er_diagram_description.md
│   └── screenshots/
│
├── tema4-ddl-dml/              # Тема 4: DDL та DML команди
│   ├── publishing_ddl.sql      — CREATE TABLE (структура БД)
│   ├── publishing_seed.sql     — INSERT (10 записів у кожну таблицю)
│   └── screenshots/
│
├── tema5-dql/                  # Тема 5: DQL команди
│   ├── queries.sql             — 19 SELECT-запитів
│   └── screenshots/
│
├── tema6-triggers/             # Тема 6: Складні SQL вирази (тригери)
│   ├── triggers.sql            — BEFORE INSERT / BEFORE UPDATE
│   └── screenshots/
│
├── tema7-subqueries-cte/       # Тема 7: Вкладені запити, CTE, VIEW
│   ├── queries.sql
│   └── screenshots/
│
└── tema8-sql-functions/        # Тема 8: Вбудовані SQL функції
    ├── queries.sql
    └── screenshots/
```

---

## Схема бази даних publishing

| Таблиця | Опис |
|---|---|
| `Authors` | Автори книг |
| `Books` | Книги (ISBN унікальний) |
| `AuthorBook` | Зв'язок M:N авторів і книг |
| `Employees` | Працівники видавництва |
| `EmployeeBook` | Зв'язок M:N співробітників і книг |
| `Contracts` | Контракти (з автором АБО співробітником) |
| `Orders` | Замовлення клієнтів |
| `OrderItem` | Позиції замовлень |

## Запуск

```bash
# Запустити MySQL (Docker)
docker run -d --name mysql-publishing \
  -e MYSQL_ROOT_PASSWORD=root123 \
  -p 3307:3306 mysql:8.0

# Створити структуру
mysql -uroot -proot123 -P3307 < tema4-ddl-dml/publishing_ddl.sql

# Заповнити даними
mysql -uroot -proot123 -P3307 publishing < tema4-ddl-dml/publishing_seed.sql
```
