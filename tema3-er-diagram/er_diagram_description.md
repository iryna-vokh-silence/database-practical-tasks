# Тема 3. Проектування реляційних БД — ER-діаграма

## Сутності та атрибути

| Сутність | Атрибут | Тип | PK | FK | Правила |
|---|---|---|---|---|---|
| Authors | AuthorID | INT | ✅ | | AUTO_INCREMENT |
| Authors | Name | VARCHAR(200) | | | NOT NULL |
| Authors | Email | VARCHAR(255) | | | UNIQUE |
| Authors | Phone | VARCHAR(50) | | | |
| Authors | Country | VARCHAR(100) | | | |
| Books | BookID | INT | ✅ | | AUTO_INCREMENT |
| Books | Title | VARCHAR(300) | | | NOT NULL |
| Books | Genre | VARCHAR(100) | | | |
| Books | ISBN | VARCHAR(32) | | | NOT NULL, UNIQUE |
| Books | PublishYear | YEAR | | | |
| Employees | EmployeeID | INT | ✅ | | AUTO_INCREMENT |
| Employees | Name | VARCHAR(200) | | | NOT NULL |
| Employees | Role | ENUM | | | NOT NULL |
| Employees | Email | VARCHAR(255) | | | UNIQUE |
| Contracts | ContractID | INT | ✅ | | AUTO_INCREMENT |
| Contracts | AuthorID | INT | | ✅ → Authors | NULL |
| Contracts | EmployeeID | INT | | ✅ → Employees | NULL |
| Contracts | ContractType | ENUM | | | NOT NULL |
| Contracts | StartDate | DATE | | | NOT NULL |
| Contracts | EndDate | DATE | | | |
| Orders | OrderID | INT | ✅ | | AUTO_INCREMENT |
| Orders | OrderDate | DATE | | | NOT NULL |
| Orders | ClientName | VARCHAR(200) | | | NOT NULL |
| Orders | Status | ENUM | | | NOT NULL |
| AuthorBook | AuthorID | INT | ✅ | ✅ → Authors | NOT NULL |
| AuthorBook | BookID | INT | ✅ | ✅ → Books | NOT NULL |
| AuthorBook | AuthorOrder | INT | | | |
| EmployeeBook | EmployeeID | INT | ✅ | ✅ → Employees | NOT NULL |
| EmployeeBook | BookID | INT | ✅ | ✅ → Books | NOT NULL |
| EmployeeBook | Task | ENUM | | | NOT NULL |
| OrderItem | OrderItemID | INT | ✅ | | AUTO_INCREMENT |
| OrderItem | OrderID | INT | | ✅ → Orders | NOT NULL |
| OrderItem | BookID | INT | | ✅ → Books | NOT NULL |
| OrderItem | Quantity | INT | | | NOT NULL, ≥1 |
| OrderItem | UnitPrice | DECIMAL(10,2) | | | NOT NULL, ≥0 |

## Зв'язки

| Від | До | Тип | Асоціативна сутність |
|---|---|---|---|
| Authors | Books | M:N | AuthorBook |
| Employees | Books | M:N | EmployeeBook |
| Books | Orders | M:N | OrderItem |
| Authors / Employees | Contracts | 1:M | — |

## Бізнес-правила
1. Книга повинна мати мінімум одного автора
2. ISBN книги є унікальним (UNIQUE)
3. Дата завершення контракту не може бути раніше дати початку (CHECK)
4. Замовлення повинно містити хоча б одну книгу
5. Контракт належить або автору, або співробітнику — не обом одночасно
