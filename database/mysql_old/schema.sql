-- =====================================================================
--  IndieNest (MVP) – Database Schema สำหรับ MySQL 8
--  วิธีใช้ใน DBeaver: เชื่อมต่อ MySQL → เปิดไฟล์นี้ → กด Alt+X (Execute Script)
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

CREATE DATABASE IF NOT EXISTS indienest
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
USE indienest;

DROP TABLE IF EXISTS bookmarks;
DROP TABLE IF EXISTS reviews;
DROP TABLE IF EXISTS games;
DROP TABLE IF EXISTS users;

-- ---------------------------------------------------------------------
-- 1) users : ผู้ใช้  ← หน้า Login / Register / Profile
-- ---------------------------------------------------------------------
CREATE TABLE users (
  user_id     INT          NOT NULL AUTO_INCREMENT,   -- PK รหัสผู้ใช้
  username    VARCHAR(50)  NOT NULL UNIQUE,           -- ชื่อผู้ใช้ (ห้ามซ้ำ)
  email       VARCHAR(100) NOT NULL UNIQUE,           -- อีเมล (ห้ามซ้ำ)
  password    VARCHAR(255) NOT NULL,                  -- เก็บเป็น hash เช่น bcrypt ห้ามเก็บรหัสจริง
  role        ENUM('player','developer') NOT NULL DEFAULT 'player',
  created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id)
);

-- ---------------------------------------------------------------------
-- 2) games : เกม  ← Create Game Form / Game Card / Game Details
-- ---------------------------------------------------------------------
CREATE TABLE games (
  game_id     INT          NOT NULL AUTO_INCREMENT,   -- PK รหัสเกม
  user_id     INT          NOT NULL,                  -- FK ผู้โพสต์เกม (role = developer)
  title       VARCHAR(150) NOT NULL,                  -- ชื่อเกม
  genre       ENUM('Horror','Puzzle','Adventure','Action','Other') NOT NULL,
  cover_url   VARCHAR(500),                           -- ลิงก์รูปปก
  itch_url    VARCHAR(500) NOT NULL,                  -- ลิงก์เกมบน itch.io
  created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,  -- ใช้เรียง Latest / Feed
  PRIMARY KEY (game_id),
  FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE CASCADE
);

-- ---------------------------------------------------------------------
-- 3) reviews : รีวิว  ← Rating & Reviews (เขียน / ดู / แก้ของตัวเอง)
--    1 คนรีวิว 1 เกมได้ครั้งเดียว (แก้ไขได้)
-- ---------------------------------------------------------------------
CREATE TABLE reviews (
  review_id   INT      NOT NULL AUTO_INCREMENT,       -- PK รหัสรีวิว
  game_id     INT      NOT NULL,                      -- FK เกมที่ถูกรีวิว
  user_id     INT      NOT NULL,                      -- FK คนเขียนรีวิว
  rating      INT      NOT NULL CHECK (rating BETWEEN 1 AND 5),  -- ดาว 1-5
  comment     TEXT,                                   -- ข้อความรีวิว
  created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (review_id),
  UNIQUE (game_id, user_id),
  FOREIGN KEY (game_id) REFERENCES games (game_id) ON DELETE CASCADE,
  FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE CASCADE
);

-- ---------------------------------------------------------------------
-- 4) bookmarks : เกมที่บันทึกไว้  ← Bookmarks / Saved Games List
--    1 คนบันทึกเกมเดิมซ้ำไม่ได้
-- ---------------------------------------------------------------------
CREATE TABLE bookmarks (
  bookmark_id INT      NOT NULL AUTO_INCREMENT,       -- PK รหัสบุ๊กมาร์ก
  user_id     INT      NOT NULL,                      -- FK เจ้าของบุ๊กมาร์ก
  game_id     INT      NOT NULL,                      -- FK เกมที่บันทึก
  created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (bookmark_id),
  UNIQUE (user_id, game_id),
  FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE CASCADE,
  FOREIGN KEY (game_id) REFERENCES games (game_id) ON DELETE CASCADE
);
