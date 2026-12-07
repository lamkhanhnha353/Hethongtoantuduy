SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @TeacherEmail NVARCHAR(256) = N'lamkhanhnha353@gmail.com';
DECLARE @ParentEmail NVARCHAR(256) = N'nhakhanhlam20@gmail.com';
DECLARE @TeacherAccountId INT;
DECLARE @ParentAccountId INT;

BEGIN TRY
    BEGIN TRANSACTION;

    SELECT @TeacherAccountId = id
    FROM [dbo].[ACCOUNT]
    WHERE phone = '0902000001' AND role = 'Teacher';

    SELECT @ParentAccountId = id
    FROM [dbo].[ACCOUNT]
    WHERE phone = '0903000001' AND role = 'Parent';

    IF @TeacherAccountId IS NULL OR @ParentAccountId IS NULL
        THROW 51000, 'Could not find the designated teacher and parent accounts.', 1;

    IF EXISTS (
        SELECT 1
        FROM [dbo].[ACCOUNT]
        WHERE NormalizedEmail IN (N'LAMKHANHNHA353@GMAIL.COM', N'NHAKHANHLAM20@GMAIL.COM')
          AND id NOT IN (@TeacherAccountId, @ParentAccountId)
    )
        THROW 51001, 'One of the requested email addresses is already assigned to another account.', 1;

    UPDATE [dbo].[ACCOUNT]
    SET Email = @TeacherEmail,
        NormalizedEmail = UPPER(@TeacherEmail)
    WHERE id = @TeacherAccountId;

    IF @@ROWCOUNT <> 1
        THROW 51002, 'Failed to update the teacher account email.', 1;

    UPDATE [dbo].[TEACHER_PROFILE]
    SET email = @TeacherEmail
    WHERE account_id = @TeacherAccountId;

    IF @@ROWCOUNT <> 1
        THROW 51003, 'Failed to update the teacher profile email.', 1;

    UPDATE [dbo].[ACCOUNT]
    SET Email = @ParentEmail,
        NormalizedEmail = UPPER(@ParentEmail)
    WHERE id = @ParentAccountId;

    IF @@ROWCOUNT <> 1
        THROW 51004, 'Failed to update the parent account email.', 1;

    COMMIT TRANSACTION;

    SELECT a.role, a.UserName, a.Email, teacher.email AS TeacherProfileEmail
    FROM [dbo].[ACCOUNT] AS a
    LEFT JOIN [dbo].[TEACHER_PROFILE] AS teacher ON teacher.account_id = a.id
    WHERE a.id IN (@TeacherAccountId, @ParentAccountId)
    ORDER BY a.role;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
