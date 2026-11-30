
IF DB_ID('RecoveryDemo') IS NULL
    CREATE DATABASE RecoveryDemo;
GO
USE RecoveryDemo;
GO
DROP TABLE IF EXISTS DirtyPageTable;
DROP TABLE IF EXISTS TransactionTable;
DROP TABLE IF EXISTS TransactionLog;
DROP TABLE IF EXISTS DataPage;
GO

CREATE TABLE DataPage (
    PageID VARCHAR(2) PRIMARY KEY,
    DataID CHAR(1),
    DataValue INT,
    PageLSN INT
);

-- nhat ky giao dich
CREATE TABLE TransactionLog (
    LSN INT PRIMARY KEY,
    TransactionID VARCHAR(5),
    RecordType VARCHAR(20),
    PageID VARCHAR(2) NULL,
    DataID CHAR(1) NULL,
    OldValue INT NULL,
    NewValue INT NULL
);

-- theo doi giao dich
CREATE TABLE TransactionTable (
    TransactionID VARCHAR(5) PRIMARY KEY,
    Status VARCHAR(20),
    LastLSN INT
);

-- theo doi trang du lieu bi thay doi
CREATE TABLE DirtyPageTable (
    PageID VARCHAR(2) PRIMARY KEY,
    RecLSN INT
);
GO

--KHOI TAO DU LIEU BAN DAU

INSERT INTO DataPage VALUES
('P1', 'X', 100, 0),
('P2', 'Y', 300, 0);

PRINT N'=== DU LIEU BAN DAU ===';

SELECT PageID, DataID, DataValue, PageLSN
FROM DataPage;
GO

--TAO NHAT KY GIAO DICH

INSERT INTO TransactionLog VALUES
(1, 'T1', 'BEGIN', NULL, NULL, NULL, NULL),
(2, 'T1', 'UPDATE', 'P1', 'X', 100, 200),
(3, 'T2', 'BEGIN', NULL, NULL, NULL, NULL),
(4, 'T2', 'UPDATE', 'P2', 'Y', 300, 400),
(5, 'T1', 'COMMIT', NULL, NULL, NULL, NULL);

PRINT N'=== NHAT KY GIAO DICH ===';

SELECT * FROM TransactionLog
ORDER BY LSN;
GO

-- MO PHONG SU CO
-- Gia dinh cac trang chua duoc ghi xuong Database.
-- Vi vay du lieu tren DataPage van la gia tri ban dau.

PRINT N'=== TRANG THAI KHI XAY RA SU CO ===';

SELECT * FROM DataPage;

SELECT * FROM TransactionLog
ORDER BY LSN;
GO

-- GIAI DOAN ANALYSIS

-- Xac dinh trang thai cac giao dich
INSERT INTO TransactionTable VALUES
('T1', 'Committed', 5),
('T2', 'Active', 4);

-- Xac dinh cac trang du lieu bi thay doi
INSERT INTO DirtyPageTable VALUES
('P1', 2),
('P2', 4);

PRINT N'=== ANALYSIS: TRANSACTION TABLE ===';

SELECT * FROM TransactionTable;

PRINT N'=== ANALYSIS: DIRTY PAGE TABLE ===';

SELECT * FROM DirtyPageTable;

PRINT N'LSN BAT DAU REDO:';

SELECT MIN(RecLSN) AS MinRecLSN
FROM DirtyPageTable;
GO

--GIAI DOAN REDO

PRINT N'=== BAT DAU REDO ===';

DECLARE @LSN INT,
        @PageID VARCHAR(2),
        @NewValue INT;

DECLARE redo_cursor CURSOR FOR
SELECT L.LSN, L.PageID, L.NewValue
FROM TransactionLog L
JOIN DirtyPageTable D
    ON L.PageID = D.PageID
WHERE L.RecordType = 'UPDATE'
  AND L.LSN >= D.RecLSN
ORDER BY L.LSN;

OPEN redo_cursor;

FETCH NEXT FROM redo_cursor
INTO @LSN, @PageID, @NewValue;

WHILE @@FETCH_STATUS = 0
BEGIN
    -- Chi REDO neu PageLSN nho hon LSN
    IF EXISTS (
        SELECT 1
        FROM DataPage
        WHERE PageID = @PageID
          AND PageLSN < @LSN
    )
    BEGIN
        UPDATE DataPage
        SET DataValue = @NewValue,
            PageLSN = @LSN
        WHERE PageID = @PageID;

        PRINT N'REDO thanh cong tai LSN '
              + CAST(@LSN AS NVARCHAR(10));
    END;

    FETCH NEXT FROM redo_cursor
    INTO @LSN, @PageID, @NewValue;
END;

CLOSE redo_cursor;
DEALLOCATE redo_cursor;

PRINT N'=== DU LIEU SAU REDO ===';

SELECT * FROM DataPage;
GO

-- GIAI DOAN UNDO

PRINT N'=== BAT DAU UNDO ===';

DECLARE @UndoLSN INT,
        @UndoPageID VARCHAR(2),
        @OldValue INT,
        @UndoTransaction VARCHAR(5);

DECLARE undo_cursor CURSOR FOR
SELECT L.LSN, L.TransactionID, L.PageID, L.OldValue
FROM TransactionLog L
JOIN TransactionTable T
    ON L.TransactionID = T.TransactionID
WHERE L.RecordType = 'UPDATE'
  AND T.Status = 'Active'
ORDER BY L.LSN DESC;

OPEN undo_cursor;

FETCH NEXT FROM undo_cursor
INTO @UndoLSN, @UndoTransaction, @UndoPageID, @OldValue;

WHILE @@FETCH_STATUS = 0
BEGIN
    UPDATE DataPage
    SET DataValue = @OldValue
    WHERE PageID = @UndoPageID;

    PRINT N'UNDO thanh cong giao dich '
          + @UndoTransaction
          + N' tai LSN '
          + CAST(@UndoLSN AS NVARCHAR(10));

    FETCH NEXT FROM undo_cursor
    INTO @UndoLSN, @UndoTransaction, @UndoPageID, @OldValue;
END;

CLOSE undo_cursor;
DEALLOCATE undo_cursor;

-- Cap nhat trang thai giao dich
UPDATE TransactionTable
SET Status = 'Aborted'
WHERE Status = 'Active';

PRINT N'=== DU LIEU SAU UNDO ===';

SELECT * FROM DataPage;

PRINT N'=== TRANG THAI GIAO DICH SAU UNDO ===';

SELECT * FROM TransactionTable;
GO

--KET QUA CUOI CUNG

PRINT N'=== KET QUA PHUC HOI CUOI CUNG ===';

SELECT
    DataID,
    DataValue,
    PageLSN
FROM DataPage
ORDER BY DataID;

PRINT N'=== KIEM TRA KET QUA ===';

SELECT
    CASE
        WHEN
            (SELECT DataValue FROM DataPage WHERE DataID = 'X') = 200
            AND
            (SELECT DataValue FROM DataPage WHERE DataID = 'Y') = 300
        THEN N'PHUC HOI THANH CONG'
        ELSE N'PHUC HOI THAT BAI'
    END AS RecoveryResult;
GO
