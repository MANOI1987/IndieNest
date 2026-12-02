-- =====================================================================
--  IndieNest (MVP) – Database Schema สำหรับ SQLite
--  ไฟล์ฐานข้อมูล: database/sqlite/indienest.db
--  วิธีใช้ใน DBeaver: เปิด Connection "IndieNest (SQLite)" → เปิดไฟล์นี้ → กด Alt+X
--
--  มีแค่ 4 ตาราง
--    users      = ผู้ใช้ (player / developer)
--    games      = เกมที่ developer โพสต์
--    reviews    = รีวิว + ดาว
--    bookmarks  = เกมที่ผู้ใช้บันทึกไว้
--
--  กติกาการตั้งชื่อ
--    PK = ชื่อตาราง(เอกพจน์) + _id   เช่น users → user_id
--    FK = ใช้ชื่อเดียวกับ PK ที่อ้างถึง  เช่น games.user_id → users.user_id
-- =====================================================================

PRAGMA foreign_keys = ON;   -- SQLite ต้องเปิดเองทุกครั้ง ไม่งั้น FK จะไม่ทำงาน

DROP TABLE IF EXISTS bookmarks;
DROP TABLE IF EXISTS reviews;
DROP TABLE IF EXISTS games;
DROP TABLE IF EXISTS users;

-- ---------------------------------------------------------------------
-- 1) users : ผู้ใช้  ← หน้า Login / Register / Profile
-- ---------------------------------------------------------------------
CREATE TABLE users (
  user_id     INTEGER PRIMARY KEY AUTOINCREMENT,      -- PK รหัสผู้ใช้
  username    TEXT NOT NULL UNIQUE,                   -- ชื่อผู้ใช้ (ห้ามซ้ำ)
  email       TEXT NOT NULL UNIQUE,                   -- อีเมล (ห้ามซ้ำ)
  password    TEXT NOT NULL,                          -- เก็บเป็น hash เช่น bcrypt ห้ามเก็บรหัสจริง
  role        TEXT NOT NULL DEFAULT 'player'
              CHECK (role IN ('player','developer')),
  created_at  TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ---------------------------------------------------------------------
-- 2) games : เกม  ← Create Game Form / Game Card / Game Details
-- ---------------------------------------------------------------------
CREATE TABLE games (
  game_id     INTEGER PRIMARY KEY AUTOINCREMENT,      -- PK รหัสเกม
  user_id     INTEGER NOT NULL,                       -- FK ผู้โพสต์เกม (role = developer)
  title       TEXT NOT NULL,                          -- ชื่อเกม
  genre       TEXT NOT NULL
              CHECK (genre IN ('Horror','Puzzle','Adventure','Action','Other')),
  cover_url   TEXT,                                   -- ลิงก์รูปปก
  itch_url    TEXT NOT NULL,                          -- ลิงก์เกมบน itch.io
  created_at  TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,  -- ใช้เรียง Latest / Feed
  FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE CASCADE
);

-- ---------------------------------------------------------------------
-- 3) reviews : รีวิว  ← Rating & Reviews (เขียน / ดู / แก้ของตัวเอง)
--    1 คนรีวิว 1 เกมได้ครั้งเดียว (แก้ไขได้)
-- ---------------------------------------------------------------------
CREATE TABLE reviews (
  review_id   INTEGER PRIMARY KEY AUTOINCREMENT,      -- PK รหัสรีวิว
  game_id     INTEGER NOT NULL,                       -- FK เกมที่ถูกรีวิว
  user_id     INTEGER NOT NULL,                       -- FK คนเขียนรีวิว
  rating      INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),  -- ดาว 1-5
  comment     TEXT,                                   -- ข้อความรีวิว
  created_at  TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE (game_id, user_id),
  FOREIGN KEY (game_id) REFERENCES games (game_id) ON DELETE CASCADE,
  FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE CASCADE
);

-- ---------------------------------------------------------------------
-- 4) bookmarks : เกมที่บันทึกไว้  ← Bookmarks / Saved Games List
--    1 คนบันทึกเกมเดิมซ้ำไม่ได้
-- ---------------------------------------------------------------------
CREATE TABLE bookmarks (
  bookmark_id INTEGER PRIMARY KEY AUTOINCREMENT,      -- PK รหัสบุ๊กมาร์ก
  user_id     INTEGER NOT NULL,                       -- FK เจ้าของบุ๊กมาร์ก
  game_id     INTEGER NOT NULL,                       -- FK เกมที่บันทึก
  created_at  TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE (user_id, game_id),
  FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE CASCADE,
  FOREIGN KEY (game_id) REFERENCES games (game_id) ON DELETE CASCADE
);
