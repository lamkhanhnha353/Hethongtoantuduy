SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @VideoUrl NVARCHAR(2048) =
    N'https://res.cloudinary.com/dys3ii0ow/video/upload/v1793207337/Kh%C3%B3a_h%E1%BB%8Dc_T%C3%ADnh_to%C3%A1n_v%C3%A0_%E1%BA%A3o_t%C3%ADnh_Soroban_cho_b%C3%A9_3_%C4%91%E1%BA%BFn_8_tu%E1%BB%95i_online-video-cutter.com_sqdbb3.mp4';

BEGIN TRY
    BEGIN TRANSACTION;

    UPDATE [dbo].[COURSE]
    SET video_url = @VideoUrl,
        updated_at = SYSUTCDATETIME()
    WHERE code IN ('FGM', 'SRB', 'LOG');

    IF @@ROWCOUNT <> 3
        THROW 51000, 'Expected to update exactly the FGM, SRB, and LOG courses.', 1;

    COMMIT TRANSACTION;
    PRINT N'Đã cập nhật video giới thiệu cho 3 khóa học.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
