-- =====================================================================
--  IndieNest (MVP) – Query ตัวอย่างสำหรับแต่ละหน้าในแอป (SQLite)
--  ใน DBeaver: วางเคอร์เซอร์ที่ query ที่ต้องการแล้วกด Ctrl+Enter
-- =====================================================================
PRAGMA foreign_keys = ON;

-- Home / Feed : เกมล่าสุด + คะแนนเฉลี่ย (Game Card)
SELECT g.game_id, g.title, g.genre, g.cover_url,
       ROUND(AVG(r.rating), 1) AS avg_rating,
       COUNT(r.review_id)      AS review_count
FROM games g
LEFT JOIN reviews r ON r.game_id = g.game_id
GROUP BY g.game_id
ORDER BY g.created_at DESC;

-- Explore Games : ค้นหาชื่อ + กรอง genre + เรียงคะแนนสูงสุด
SELECT g.game_id, g.title, g.genre, ROUND(AVG(r.rating), 1) AS avg_rating
FROM games g
LEFT JOIN reviews r ON r.game_id = g.game_id
WHERE g.title LIKE '%Block%'
  AND g.genre = 'Puzzle'
GROUP BY g.game_id
ORDER BY avg_rating DESC;

-- Hidden Gems : รีวิวน้อย (1-5) แต่คะแนนเฉลี่ย >= 4
SELECT g.game_id, g.title, g.genre,
       ROUND(AVG(r.rating), 1) AS avg_rating,
       COUNT(r.review_id)      AS review_count
FROM games g
JOIN reviews r ON r.game_id = g.game_id
GROUP BY g.game_id
HAVING COUNT(r.review_id) <= 5 AND AVG(r.rating) >= 4;

-- Game Details : ข้อมูลเกม + ชื่อ developer
SELECT g.*, u.username AS developer_name
FROM games g
JOIN users u ON u.user_id = g.user_id
WHERE g.game_id = 1;

-- Game Details : รีวิวทั้งหมดของเกม
SELECT r.rating, r.comment, r.created_at, u.username
FROM reviews r
JOIN users u ON u.user_id = r.user_id
WHERE r.game_id = 1
ORDER BY r.created_at DESC;

-- Bookmarks : เกมที่ user_id = 1 บันทึกไว้
SELECT g.game_id, g.title, g.genre, b.created_at AS saved_at
FROM bookmarks b
JOIN games g ON g.game_id = b.game_id
WHERE b.user_id = 1;

-- Developer Profile : เกมที่ developer user_id = 3 โพสต์
SELECT game_id, title, genre, created_at
FROM games
WHERE user_id = 3;
