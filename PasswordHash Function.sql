--Password Hashing Function
CREATE FUNCTION dbo.fn_HashPassword
(
	@Password VARCHAR(100),
	@Salt VARBINARY (16) --Unique random binary value added to strengthen the hash
)
RETURNS VARBINARY(64)
AS
BEGIN

	--Ensuring 2 identical passwords produce different hashes by combining salt and password
	RETURN HASHBYTES ('SHA2_512', CAST(@Salt AS VARCHAR(50)) + @Password)
END
GO

CREATE TABLE Admins (
	AdminID	INT	IDENTITY(1,1) PRIMARY KEY,
	UserName NVARCHAR(50) NOT NULL,
	FirstName NVARCHAR(50),
	Surname NVARCHAR(50),
	PasswordHash VARBINARY(64) NOT NULL, --Stores the hashed password, never plain text
	PasswordSalt VARBINARY(16) NOT NULL CRYPT_GEN_RANDOM(16), --Auto-generates a random salt
	AdminRole NVARCHAR(20),
	LastLogin DATETIME,
	CONSTRAINT UQ_UserName UNIQUE (UserName)
);
GO

-- Insert Sarah Miller - SuperUser
DECLARE @SaltSarah VARBINARY(16) = CRYPT_GEN_RANDOM(16); -- Randomly generates Sarah's unique salt
INSERT INTO Admins (UserName, FirstName, Surname, PasswordHash, PasswordSalt, AdminRole)
VALUES (
'superadmin',
N'Sarah',
N'Miller',
dbo.fn_HashPassword('Sarah@Secure1!', @SaltSarah), -- Hash generated from random salt + password
@SaltSarah, -- Same salt saved for future login verification
'SuperUser'
);
GO

-- Insert Tom Wilson - Sales
DECLARE @SaltTom VARBINARY(16) = CRYPT_GEN_RANDOM(16);
INSERT INTO Admins (UserName, FirstName, Surname, PasswordHash, PasswordSalt, AdminRole)
VALUES (
'ticket_mgr',
N'Tom',
N'Wilson',
dbo.fn_HashPassword('Tom@Secure2!', @SaltTom), 
@SaltTom,
'Sales'
);
GO

-- Insert Anna Lee - Operator
DECLARE @SaltAnna VARBINARY(16) = CRYPT_GEN_RANDOM(16); 
INSERT INTO Admins (UserName, FirstName, Surname, PasswordHash, PasswordSalt, AdminRole)
VALUES (
'match_coord',
N'Anna',
N'Lee',
dbo.fn_HashPassword('Anna@Secure3!', @SaltAnna), 
@SaltAnna,
'Operator'
);
GO

-- Verify hashes are full SHA2_512 binary values and salts are random binary values
SELECT AdminID, UserName, FirstName, Surname, PasswordSalt, PasswordHash, AdminRole
FROM Admins;
GO