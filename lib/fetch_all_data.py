import requests
import json
import time

# ============================================================
# CONFIG
# ============================================================
BASE_URL = "https://api.fikaro.ir/tmlinks/v1"
API_KEY = "apck_play_ef57b3b568d033473730f856e7361d652e50384b76059bd3245d45fb8c64662f"

HEADERS = {
    "Authorization": f"Bearer {API_KEY}",
    "Content-Type": "application/json"
}

# ============================================================
# تابع با مدیریت Rate Limit
# ============================================================
def fetch_with_retry(endpoint, params=None, max_retries=5, base_delay=2):
    """
    دریافت داده با مدیریت Rate Limit و Retry
    """
    all_data = []
    cursor = None
    page = 0
    retry_count = 0

    print(f"\n{'='*60}")
    print(f"📥 Fetching: {endpoint}")
    print(f"{'='*60}")

    while True:
        page += 1
        query_params = {"limit": "20"}

        if params:
            query_params.update(params)

        if cursor:
            query_params["cursor"] = cursor

        print(f"📄 Page {page}: Fetching... (cursor: {cursor if cursor else 'Start'})")

        try:
            response = requests.get(
                f"{BASE_URL}{endpoint}",
                headers=HEADERS,
                params=query_params,
                timeout=30
            )

            if response.status_code == 429:
                retry_count += 1
                if retry_count > max_retries:
                    print(f"❌ Max retries ({max_retries}) exceeded for {endpoint}")
                    break

                wait_time = base_delay * retry_count
                print(f"⚠️ Rate Limit! Waiting {wait_time} seconds before retry...")
                time.sleep(wait_time)
                page -= 1
                continue

            if response.status_code != 200:
                print(f"❌ Error {response.status_code}: {response.text}")
                break

            data = response.json()
            items = data.get("data", [])
            pagination = data.get("pagination", {})

            if not items:
                print(f"⚠️ No more data")
                break

            all_data.extend(items)
            cursor = pagination.get("nextCursor")
            retry_count = 0

            print(f"   ✅ Received: {len(items)} items")
            print(f"   📊 Total so far: {len(all_data)}")
            print(f"   🔄 Next cursor: {cursor if cursor else 'None (DONE)'}")

            if not cursor:
                print(f"   🏁 All pages fetched!")
                break

            time.sleep(0.5)

        except requests.exceptions.RequestException as e:
            print(f"❌ Request error: {e}")
            retry_count += 1
            if retry_count > max_retries:
                break
            wait_time = base_delay * retry_count
            print(f"⚠️ Retrying in {wait_time} seconds...")
            time.sleep(wait_time)
            page -= 1

    print(f"\n✅ TOTAL: {len(all_data)} items from {endpoint}")
    return all_data


def fetch_all_categories():
    """گرفتن کامل همه دسته‌بندی‌ها"""
    print("\n" + "🚀" * 20)
    print("📂 STEP 1: FETCHING ALL CATEGORIES")
    print("🚀" * 20)

    categories = fetch_with_retry(
        endpoint="/profile_categories",
        params={"is_active": "true"}
    )

    return categories


def fetch_all_items():
    """گرفتن کامل همه آیتم‌ها"""
    print("\n" + "🚀" * 20)
    print("📦 STEP 2: FETCHING ALL ITEMS")
    print("🚀" * 20)

    items = fetch_with_retry(
        endpoint="/category_items",
        params={"is_active": "true"}
    )

    return items


def print_all_categories(categories):
    """چاپ کامل همه دسته‌بندی‌ها"""
    print("\n" + "="*80)
    print("📊 ALL CATEGORIES - COMPLETE DATA")
    print("="*80)
    print(f"📌 Total: {len(categories)} categories\n")

    if not categories:
        print("⚠️ No categories found!")
        return

    print(f"{'#':<4} {'ID':<38} {'Name':<30} {'Type':<12} {'Profile ID':<38} {'Active':<8} {'Created':<20}")
    print("-" * 180)

    for i, cat in enumerate(categories, 1):
        cat_id = cat.get("id", "N/A")
        name = cat.get("name_fa", "Unnamed")[:28]
        cat_type = cat.get("type", "N/A")
        profile_id = cat.get("profiles_id", "N/A")
        is_active = "✅" if cat.get("is_active") else "❌"
        created = cat.get("createdAt", "N/A")[:19] if cat.get("createdAt") else "N/A"

        print(f"{i:<4} {cat_id:<38} {name:<30} {cat_type:<12} {profile_id:<38} {is_active:<8} {created:<20}")

    # JSON کامل برای هر دسته‌بندی
    print("\n" + "="*80)
    print("📄 COMPLETE CATEGORIES - JSON FORMAT")
    print("="*80)

    for i, cat in enumerate(categories, 1):
        name = cat.get('name_fa', 'Unnamed')
        print(f"\n{i}. {name} (ID: {cat.get('id', 'N/A')})")
        print("-" * 60)
        print(json.dumps(cat, ensure_ascii=False, indent=2))
        print("-" * 60)


def print_all_items_complete(items):
    """
    چاپ کامل همه آیتم‌ها با تمام فیلدها
    """
    print("\n" + "="*80)
    print("📦 ALL ITEMS - COMPLETE DATA (ALL 123 ITEMS)")
    print("="*80)
    print(f"📌 Total: {len(items)} items\n")

    if not items:
        print("⚠️ No items found!")
        return

    # ============================================================
    # جدول کامل با همه فیلدها
    # ============================================================
    print("📋 TABLE VIEW - ALL FIELDS")
    print("="*80)
    print(f"{'#':<5} {'ID':<38} {'Title':<30} {'Category ID':<38} {'Image':<50} {'Price':<15} {'Link':<30} {'Active':<8}")
    print("-" * 210)

    for i, item in enumerate(items, 1):
        item_id = item.get("id", "N/A")
        title = (item.get("title") or "Untitled")[:28]
        cat_id = item.get("profile_categories_id", "N/A")
        image = (item.get("image_url") or "No image")[:48]
        price = (item.get("price") or "N/A")[:13]
        link = (item.get("click_url") or "No link")[:28]
        is_active = "✅" if item.get("is_active") else "❌"

        print(f"{i:<5} {item_id:<38} {title:<30} {cat_id:<38} {image:<50} {price:<15} {link:<30} {is_active:<8}")

        # چاپ توضیحات اگر وجود داشته باشد
        desc = item.get("description")
        if desc:
            print(f"      📝 Description: {desc[:100]}{'...' if len(desc) > 100 else ''}")

    print("\n" + "="*80)

    # ============================================================
    # JSON کامل برای هر آیتم (همه 123 عدد)
    # ============================================================
    print("📄 COMPLETE ITEMS - JSON FORMAT (ALL ITEMS)")
    print("="*80)

    for i, item in enumerate(items, 1):
        title = item.get("title") or "Untitled"
        print(f"\n{i}. {title} (ID: {item.get('id', 'N/A')})")
        print("-" * 60)

        # مرتب‌سازی کلیدها برای نمایش بهتر
        sorted_item = dict(sorted(item.items()))
        print(json.dumps(sorted_item, ensure_ascii=False, indent=2))
        print("-" * 60)

    # ============================================================
    # گروه‌بندی بر اساس دسته‌بندی با تمام جزئیات
    # ============================================================
    print("\n" + "="*80)
    print("📂 ITEMS GROUPED BY CATEGORY (COMPLETE)")
    print("="*80)

    groups = {}
    for item in items:
        cid = item.get("profile_categories_id", "unknown")
        if cid not in groups:
            groups[cid] = []
        groups[cid].append(item)

    sorted_groups = sorted(groups.items(), key=lambda x: len(x[1]), reverse=True)

    for cid, items_list in sorted_groups:
        print(f"\n📌 Category ID: {cid}")
        print(f"   Total Items: {len(items_list)}")
        print(f"   {'-'*60}")

        for idx, item in enumerate(items_list, 1):
            title = item.get("title") or "Untitled"
            has_image = "🖼️" if item.get("image_url") else "📝"
            price = f"💰 {item.get('price')}" if item.get("price") else ""
            link = f"🔗 {item.get('click_url')}" if item.get("click_url") else ""
            desc = item.get("description")
            is_active = "✅" if item.get("is_active") else "❌"

            print(f"      {idx}. {has_image} {title} {price} {link} {is_active}")
            if desc:
                print(f"         📝 Description: {desc[:150]}{'...' if len(desc) > 150 else ''}")


def print_statistics(categories, items):
    """چاپ آمار دقیق"""
    print("\n" + "="*80)
    print("📈 STATISTICS")
    print("="*80)

    # آمار دسته‌بندی‌ها
    print("\n📂 CATEGORIES:")
    print(f"   • Total: {len(categories)}")

    types = {}
    for cat in categories:
        t = cat.get("type", "unknown")
        if t not in types:
            types[t] = {"total": 0, "active": 0}
        types[t]["total"] += 1
        if cat.get("is_active"):
            types[t]["active"] += 1

    for t, stats in types.items():
        print(f"      - {t}: {stats['total']} total, {stats['active']} active")

    # آمار آیتم‌ها
    print("\n📦 ITEMS:")
    print(f"   • Total: {len(items)}")

    if items:
        with_image = len([i for i in items if i.get("image_url")])
        with_price = len([i for i in items if i.get("price")])
        with_title = len([i for i in items if i.get("title")])
        with_link = len([i for i in items if i.get("click_url")])
        with_description = len([i for i in items if i.get("description")])

        print(f"      - With image: {with_image} ({with_image/len(items)*100:.1f}%)")
        print(f"      - With price: {with_price} ({with_price/len(items)*100:.1f}%)")
        print(f"      - With title: {with_title} ({with_title/len(items)*100:.1f}%)")
        print(f"      - With link: {with_link} ({with_link/len(items)*100:.1f}%)")
        print(f"      - With description: {with_description} ({with_description/len(items)*100:.1f}%)")

    # ارتباط
    cat_ids = {cat.get("id") for cat in categories if cat.get("id")}
    item_cat_ids = {item.get("profile_categories_id") for item in items if item.get("profile_categories_id")}

    print("\n🔗 CATEGORY-ITEM RELATIONSHIP:")
    print(f"   • Categories with items: {len(cat_ids.intersection(item_cat_ids))}")
    print(f"   • Categories WITHOUT items: {len(cat_ids - item_cat_ids)}")

    if cat_ids - item_cat_ids:
        print("   • Categories with NO items:")
        for cat in categories:
            if cat.get("id") in (cat_ids - item_cat_ids):
                print(f"      - {cat.get('name_fa', 'Unnamed')} (ID: {cat.get('id')})")


def save_to_json(categories, items, filename="fikaro_data.json"):
    """ذخیره در فایل JSON"""
    data = {
        "categories": {
            "count": len(categories),
            "data": categories
        },
        "items": {
            "count": len(items),
            "data": items
        },
        "summary": {
            "total_categories": len(categories),
            "total_items": len(items),
            "categories_with_items": len({cat.get("id") for cat in categories if cat.get("id")}.intersection(
                {item.get("profile_categories_id") for item in items if item.get("profile_categories_id")}
            ))
        }
    }

    with open(filename, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)

    print(f"\n💾 All data saved to {filename}")


def main():
    start_time = time.time()

    print("\n" + "="*60)
    print("🔥 STARTING: FETCH ALL DATA")
    print("="*60)

    # دریافت دسته‌بندی‌ها
    categories = fetch_all_categories()
    print_all_categories(categories)

    # دریافت آیتم‌ها
    items = fetch_all_items()
    print_all_items_complete(items)

    # آمار
    print_statistics(categories, items)

    # ذخیره
    save_to_json(categories, items)

    elapsed = time.time() - start_time
    print("\n" + "="*60)
    print(f"✅ DONE! Time: {elapsed:.2f}s")
    print(f"📊 Categories: {len(categories)}")
    print(f"📦 Items: {len(items)}")
    print("="*60)


if __name__ == "__main__":
    main()