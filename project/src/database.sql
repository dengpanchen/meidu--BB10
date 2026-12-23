-- Reconstructed verbatim from Reader10.so .rodata (QSQLITE, ./data/qapps_br.db)

DROP TABLE IF EXISTS book;
CREATE TABLE IF NOT EXISTS book (                 id INTEGER PRIMARY KEY AUTOINCREMENT,                 name VARCHAR ,                 path VARCHAR ,                 lastPosition INTEGER ,                 lastTime INTEGER ,                 length INTEGER ,                 flag BOOLEAN ,                  encode VARCHAR  );

DROP TABLE IF EXISTS setting;
CREATE TABLE IF NOT EXISTS setting (                 id INTEGER ,                 recVibrate BOOLEAN ,                 recLedBlink BOOLEAN ,                 recSoundTip BOOLEAN ,                 recWhenStart BOOLEAN ,                 recKeepLightOn BOOLEAN ,                 recBackground BOOLEAN ,                 recFormatIndex INTEGER ,                 recQualityIndex INTEGER ,                 recGainIndex INTEGER ,                 recPostIndex INTEGER ,                 recStorageIndex INTEGER ,                 recNoteAheadTime INTEGER ,                 recTimeCounterFontIndex INTEGER ,                 recDefaultFolderId INTEGER ,                 playPauseWhenEdit BOOLEAN ,                 playStepIndex INTEGER ,                 playAutoPlay BOOLEAN ,                 cmDelConfirm BOOLEAN ,                 cmShowTip BOOLEAN ,                 cmShowHelp VARCHAR ,                 cmTimeIndex INTEGER ,                 cmDateIndex INTEGER ,                 cmThemeIndex INTEGER ,                 cmPwd VARCHAR ,                 cmPwdQ VARCHAR ,                 cmPwdA VARCHAR ,                  cmSortOrderIndex VARCHAR ,                 cmSortByIndex VARCHAR ,                 cmHumanizedTime VARCHAR  );

INSERT INTO book (name, path, lastPosition, lastTime, length, flag, encode ) VALUES(:name, :path, :lastPosition, :lastTime, :length, :flag, :encode );
INSERT INTO setting (id, recVibrate, recLedBlink, recSoundTip, recWhenStart, recKeepLightOn, recBackground, recFormatIndex, recQualityIndex, recGainIndex, recPostIndex, recStorageIndex, recNoteAheadTime, recTimeCounterFontIndex, recDefaultFolderId, playPauseWhenEdit, playStepIndex, playAutoPlay, cmDelConfirm, cmShowTip, cmShowHelp, cmTimeIndex, cmDateIndex, cmThemeIndex, cmPwd, cmPwdQ, cmPwdA, cmSortOrderIndex, cmSortByIndex, cmHumanizedTime ) VALUES(:id, :recVibrate, :recLedBlink, :recSoundTip, :recWhenStart, :recKeepLightOn, :recBackground, :recFormatIndex, :recQualityIndex, :recGainIndex, :recPostIndex, :recStorageIndex, :recNoteAheadTime, :recTimeCounterFontIndex, :recDefaultFolderId, :playPauseWhenEdit, :playStepIndex, :playAutoPlay, :cmDelConfirm, :cmShowTip, :cmShowHelp, :cmTimeIndex, :cmDateIndex, :cmThemeIndex, :cmPwd, :cmPwdQ, :cmPwdA, :cmSortOrderIndex, :cmSortByIndex, :cmHumanizedTime );

UPDATE book SET lastTime = :lastTime WHERE id = :id;
UPDATE book SET flag = :flag WHERE id = :id;
UPDATE book SET name = :name, path = :path, lastPosition = :lastPosition, lastTime = :lastTime, length = :length, flag = :flag, encode = :encode WHERE id = :id;
DELETE FROM book WHERE id=:id;
SELECT * FROM book WHERE path='%1';
SELECT * FROM book ORDER BY lastTime DESC limit 0,;
SELECT * FROM book where flag='true';
SELECT * FROM setting WHERE id = :id;
