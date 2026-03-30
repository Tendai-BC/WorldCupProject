-- SECURITY TRIGGER 1: Audit Admin Account Updates
-- Logs the old values before the change was made into AdminLogs for accountability

CREATE TRIGGER trg_AuditAdminUpdate
ON Admins
AFTER UPDATE
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @AdminID INT;
	DECLARE @OldValues VARCHAR(MAX);
	DECLARE @UserName VARCHAR(50);

SELECT
@AdminID = d.AdminID,
@UserName = d.UserName,
@OldValues = 'UserName: ' + d.UserName
			+ ' | Role: ' + ISNULL(d.AdminRole, 'N/A')
			+ ' | LastLogin: ' + ISNULL(CONVERT(VARCHAR, d.LastLogin, 120), 'Never')
FROM deleted d;

-- Creating a trail of what was changed and when
INSERT INTO AdminLogs (AdminID, ActionType, AffectedTable, OldValue)
VALUES (
@AdminID,
'UPDATE',
'Admins',
'Admin account updated | Previous values: ' + @OldValues
);
END;
GO


-- VERIFICATION OF TRIGGER 1, Updating an admin record and checking the log
UPDATE Admins SET AdminRole = 'Operator' WHERE UserName = 'superadmin';
SELECT TOP 1 * FROM AdminLogs ORDER BY LogID DESC;
GO


-- SECURITY TRIGGER 2: Prevent Admin Account Deletion
-- Completely blocks any DELETE attempt and logs the attempted deletion for security review
CREATE TRIGGER trg_PreventAdminDeletion
ON Admins
INSTEAD OF DELETE
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @AdminID INT;
	DECLARE @UserName VARCHAR(50);

	-- Capture the details of the admin someone tried to delete
	SELECT
		@AdminID = d.AdminID,
		@UserName = d.UserName
	FROM deleted d;

-- Log the attempted deletion as a security alert and the delete is blocked but the attempt is recorded
	INSERT INTO AdminLogs (AdminID, ActionType, AffectedTable, OldValue)
	VALUES (
		@AdminID,
		'DELETE BLOCKED',
		'Admins',
		'Unauthorised deletion attempt on admin account: ' + @UserName
		+ ' | Attempted at: ' + CONVERT(VARCHAR, GETDATE(), 120)
		);

-- Raise an error to notify whoever attempted the deletion
RAISERROR('Admin account deletion is not permitted. The attempt has been logged.', 16, 1);
END;
GO


-- VERIFICATION OF TRIGGER 2
-- Attempt to delete an admin and confirm it is blocked
-- Then check the log to confirm the attempt was recorded

DELETE FROM Admins WHERE UserName = 'superadmin';
SELECT TOP 1 * FROM AdminLogs ORDER BY LogID DESC;
GO


-- SECURITY TRIGGER 3: Log Admin Login Activity
-- Watches for changes to the LastLogin column to track when admins log in
CREATE TRIGGER trg_LogAdminLogin
ON Admins
AFTER UPDATE
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @AdminID INT;
	DECLARE @UserName VARCHAR(50);
	DECLARE @LoginTime VARCHAR(50);

	-- Only proceed if the LastLogin column was specifically updated
	IF UPDATE(LastLogin)
	BEGIN
	-- Capture the admin details from the inserted snapshot
		SELECT
			@AdminID = i.AdminID,
			@UserName = i.UserName,
			@LoginTime = CONVERT(VARCHAR, i.LastLogin, 120)
		FROM inserted i;

		-- Log the login event with the timestamp
		INSERT INTO AdminLogs (AdminID, ActionType, AffectedTable, OldValue)
		VALUES (
			@AdminID,
			'LOGIN',
			'Admins',
			'Admin login recorded | User: ' + @UserName + ' | LoginTime: ' + @LoginTime
		);
		END;
	END;
GO

UPDATE Admins SET LastLogin = GETDATE() WHERE UserName = 'ticket_mgr';
SELECT TOP 1 * FROM AdminLogs ORDER BY LogID DESC;
GO