CREATE DATABASE BlogDB

ON PRIMARY
(
    NAME = BlogDB_Primary,
    FILENAME = 'C:\SQLData\BlogDB.mdf',
    SIZE = 20MB,
    MAXSIZE = 200MB,
    FILEGROWTH = 5MB
),

FILEGROUP FG_BlogData
(
    NAME = BlogDB_Secondary,
    FILENAME = 'C:\SQLData\BlogDB_Secondary.ndf',
    SIZE = 20MB,
    MAXSIZE = 200MB,
    FILEGROWTH = 5MB
)

LOG ON
(
    NAME = BlogDB_Log1,
    FILENAME = 'C:\SQLData\BlogDB_Log1.ldf',
    SIZE = 10MB,
    MAXSIZE = 100MB,
    FILEGROWTH = 5MB
),
(
    NAME = BlogDB_Log2,
    FILENAME = 'C:\SQLData\BlogDB_Log2.ldf',
    SIZE = 10MB,
    MAXSIZE = 100MB,
    FILEGROWTH = 5MB
);
GO
