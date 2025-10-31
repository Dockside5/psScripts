DECLARE @DatabaseName NVARCHAR(255)
DECLARE @UserName NVARCHAR(255)
DECLARE @Command NVARCHAR(MAX)

-- Temporary table to store orphaned users
IF OBJECT_ID('tempdb..#OrphanUsers') IS NOT NULL
DROP TABLE #OrphanUsers

CREATE TABLE #OrphanUsers (DatabaseName NVARCHAR(255), UserName NVARCHAR(255))

-- Cursor to iterate through all databases
DECLARE database_cursor CURSOR FOR
SELECT name
FROM sys.databases
WHERE state_desc = 'ONLINE' AND name NOT IN ('master', 'tempdb', 'model', 'msdb')

OPEN database_cursor
FETCH NEXT FROM database_cursor INTO @DatabaseName

WHILE @@FETCH_STATUS = 0
BEGIN
-- Identify orphaned users in the current database
SET @Command = '
INSERT INTO #OrphanUsers (DatabaseName, UserName)
SELECT ''' + @DatabaseName + ''', name
FROM [' + @DatabaseName + ']..sysusers
WHERE issqluser = 1 AND sid IS NOT NULL AND sid <> 0x0
AND SUSER_SNAME(sid) IS NULL'
EXEC sp_executesql @Command

FETCH NEXT FROM database_cursor INTO @DatabaseName
END

CLOSE database_cursor
DEALLOCATE database_cursor

-- Cursor to fix orphaned users
DECLARE user_cursor CURSOR FOR
SELECT DatabaseName, UserName FROM #OrphanUsers

OPEN user_cursor
FETCH NEXT FROM user_cursor INTO @DatabaseName, @UserName

WHILE @@FETCH_STATUS = 0
BEGIN
PRINT 'Fixing orphaned user: ' + @UserName + ' in database: ' + @DatabaseName

SET @Command = '
USE [' + @DatabaseName + '];
EXEC sp_change_users_login ''Update_One'', ''' + @UserName + ''', ''' + @UserName + ''';'
EXEC sp_executesql @Command

FETCH NEXT FROM user_cursor INTO @DatabaseName, @UserName
END

CLOSE user_cursor
DEALLOCATE user_cursor

DROP TABLE #OrphanUsers