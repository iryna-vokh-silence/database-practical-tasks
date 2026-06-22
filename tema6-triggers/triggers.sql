-- ===============================
-- Тема 6. Складні SQL вирази — Тригери
-- База даних: publishing
-- ===============================
USE publishing;

-- Задача 1 & 2. Створення тригерів BEFORE INSERT та BEFORE UPDATE
-- для таблиці Contracts з перевіркою бізнес-правил

DROP TRIGGER IF EXISTS trg_contracts_bi;
DROP TRIGGER IF EXISTS trg_contracts_bu;

-- BEFORE INSERT: перевірка нових контрактів
CREATE TRIGGER trg_contracts_bi
BEFORE INSERT ON Contracts
FOR EACH ROW
BEGIN
  -- 1. Рівно одне з AuthorID/EmployeeID має бути NOT NULL
  IF (NEW.AuthorID IS NULL AND NEW.EmployeeID IS NULL)
     OR (NEW.AuthorID IS NOT NULL AND NEW.EmployeeID IS NOT NULL) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Exactly one of AuthorID or EmployeeID must be set';
  END IF;

  -- 2. ContractType має відповідати власнику
  IF (NEW.AuthorID IS NOT NULL AND NEW.ContractType <> 'Author')
     OR (NEW.EmployeeID IS NOT NULL AND NEW.ContractType <> 'Employee') THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'ContractType must match owner (Author/Employee)';
  END IF;

  -- 3. EndDate >= StartDate (або NULL)
  IF NEW.EndDate IS NOT NULL AND NEW.EndDate < NEW.StartDate THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'EndDate must be >= StartDate';
  END IF;
END;

-- BEFORE UPDATE: аналогічні перевірки при оновленні
CREATE TRIGGER trg_contracts_bu
BEFORE UPDATE ON Contracts
FOR EACH ROW
BEGIN
  IF (NEW.AuthorID IS NULL AND NEW.EmployeeID IS NULL)
     OR (NEW.AuthorID IS NOT NULL AND NEW.EmployeeID IS NOT NULL) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Exactly one of AuthorID or EmployeeID must be set';
  END IF;

  IF (NEW.AuthorID IS NOT NULL AND NEW.ContractType <> 'Author')
     OR (NEW.EmployeeID IS NOT NULL AND NEW.ContractType <> 'Employee') THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'ContractType must match owner (Author/Employee)';
  END IF;

  IF NEW.EndDate IS NOT NULL AND NEW.EndDate < NEW.StartDate THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'EndDate must be >= StartDate';
  END IF;
END;


-- Задача 3. Перевірка роботи тригерів

-- ✅ Коректна вставка (очікується успіх)
INSERT INTO Contracts (AuthorID, EmployeeID, ContractType, StartDate, EndDate)
VALUES (1, NULL, 'Author', '2025-06-01', '2025-12-31');

-- ❌ Помилка 1: два власники (AuthorID і EmployeeID одночасно)
-- INSERT INTO Contracts (AuthorID, EmployeeID, ContractType, StartDate)
-- VALUES (1, 1, 'Author', '2025-06-01');
-- Очікується: ERROR 1644 — Exactly one of AuthorID or EmployeeID must be set

-- ❌ Помилка 2: неправильний тип контракту
-- INSERT INTO Contracts (AuthorID, EmployeeID, ContractType, StartDate)
-- VALUES (1, NULL, 'Employee', '2025-06-01');
-- Очікується: ERROR 1644 — ContractType must match owner (Author/Employee)

-- ❌ Помилка 3: некоректні дати
-- INSERT INTO Contracts (AuthorID, EmployeeID, ContractType, StartDate, EndDate)
-- VALUES (1, NULL, 'Author', '2025-12-01', '2025-01-01');
-- Очікується: ERROR 1644 — EndDate must be >= StartDate


-- Задача 4. Аналітична перевірка актуальних контрактів
SELECT ContractID, ContractType, StartDate, EndDate
FROM Contracts
ORDER BY StartDate DESC;
