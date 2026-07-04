#!/bin/bash

# تنظیمات
SERVER="87.107.12.194"
PORT="9011"
USER="root"
PASSWORD="27@Zar74"
REMOTE_PATH="/var/www/tmlinks"

# رنگ‌ها برای خروجی بهتر
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}🚀 شروع فرآیند دیپلوی...${NC}"

# مرحله ۱: بیلد پروژه
echo -e "${YELLOW}📦 در حال بیلد گرفتن از پروژه...${NC}"
flutter build web --release

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ خطا در بیلد پروژه!${NC}"
    exit 1
fi
echo -e "${GREEN}✅ بیلد با موفقیت انجام شد${NC}"

# مرحله ۲: حذف فایل‌های قدیمی روی سرور
echo -e "${YELLOW}🗑️  در حال حذف فایل‌های قدیمی روی سرور...${NC}"
sshpass -p "$PASSWORD" ssh -p $PORT $USER@$SERVER "rm -rf $REMOTE_PATH/*"

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ خطا در حذف فایل‌های قدیمی!${NC}"
    exit 1
fi
echo -e "${GREEN}✅ فایل‌های قدیمی حذف شدند${NC}"

# مرحله ۳: آپلود فایل‌های جدید
echo -e "${YELLOW}📤 در حال آپلود فایل‌های جدید به سرور...${NC}"
sshpass -p "$PASSWORD" scp -P $PORT -r build/web/* $USER@$SERVER:$REMOTE_PATH/

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ خطا در آپلود فایل‌ها!${NC}"
    exit 1
fi
echo -e "${GREEN}✅ آپلود با موفقیت انجام شد${NC}"

echo -e "${GREEN}🎉 دیپلوی با موفقیت کامل شد!${NC}"
echo -e "${GREEN}🌐 آدرس: http://$SERVER${NC}"