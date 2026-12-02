#!/bin/sh
# สร้าง indienest.db และ test.db ใหม่จากไฟล์ SQL แล้วคัดลอกเข้าแอป (IndieNest/Database/)
# วิธีใช้: sh database/sqlite/build.sh   (รันจากโฟลเดอร์ไหนก็ได้)
set -e
cd "$(dirname "$0")"

rm -f indienest.db test.db
sqlite3 indienest.db < schema.sql
sqlite3 indienest.db < seed.sql
sqlite3 test.db < schema.sql
sqlite3 test.db < test_data.sql

APP_DB_DIR=../../IndieNest/Database
mkdir -p "$APP_DB_DIR"
cp indienest.db test.db "$APP_DB_DIR/"

echo "สร้าง indienest.db และ test.db เสร็จ แล้วคัดลอกไปที่ IndieNest/Database/ แล้ว"
