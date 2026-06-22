"""
Тема 9. Обробка та візуалізація даних засобами Python
База даних: publishing (MySQL)
"""

import mysql.connector
import pandas as pd
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import matplotlib.ticker as mticker
import seaborn as sns
import os

# ─── 1. Підключення до MySQL ───────────────────────────────────────────────
conn = mysql.connector.connect(
    host='127.0.0.1',
    port=3307,
    user='root',
    password='root123',
    database='publishing',
    charset='utf8mb4',
    use_unicode=True
)
cursor = conn.cursor()
cursor.execute("SET NAMES utf8mb4")
cursor.execute("SET CHARACTER SET utf8mb4")
cursor.close()
print("✅ Підключення до MySQL успішне")

# ─── Фікс подвійного кодування latin-1/utf-8 ─────────────────────────────
def fix_enc(val):
    if not isinstance(val, str):
        return val
    # MySQL connector mixed-decodes UTF-8 bytes: U+0080-U+00FF via latin-1,
    # but some C1 bytes (e.g. 0x96→'–') via cp1252. Reconstruct original bytes.
    try:
        raw = b''.join(
            c.encode('cp1252') if ord(c) > 0xFF else bytes([ord(c)])
            for c in val
        )
        return raw.decode('utf-8')
    except Exception:
        return val

def fix_df(df):
    for col in df.select_dtypes(include='object').columns:
        df[col] = df[col].apply(fix_enc)
    return df

# ─── 2. Імпорт таблиць у DataFrame ────────────────────────────────────────
dfs = {}
for table in ['Authors', 'Books', 'Employees', 'Contracts',
              'Orders', 'OrderItem', 'AuthorBook', 'EmployeeBook']:
    key = table.lower()
    dfs[key] = fix_df(pd.read_sql(f"SELECT * FROM `{table}`", conn))
    print(f"  {table}: {len(dfs[key])} рядків, {list(dfs[key].columns)}")

# ─── 3. Очищення та перевірка ──────────────────────────────────────────────
print("\n📋 Перевірка NULL-значень:")
for name, df in dfs.items():
    nulls = df.isnull().sum().sum()
    dups  = df.duplicated().sum()
    print(f"  {name}: NULL={nulls}, дублікати={dups}")

# Типи колонок
dfs['orders']['OrderDate'] = pd.to_datetime(dfs['orders']['OrderDate'])
dfs['contracts']['StartDate'] = pd.to_datetime(dfs['contracts']['StartDate'])

# ─── 4. Розрахунок KPI ────────────────────────────────────────────────────
oi = dfs['orderitem'].copy()
oi['Revenue'] = oi['Quantity'] * oi['UnitPrice']

# KPI-1: виручка по книгах
book_rev = (
    oi.merge(dfs['books'][['BookID','Title','Genre']], on='BookID')
      .groupby(['BookID','Title','Genre'])['Revenue'].sum()
      .reset_index()
      .sort_values('Revenue', ascending=False)
)

# KPI-2: топ-автори по виручці
author_rev = (
    oi.merge(dfs['authorbook'], on='BookID')
      .merge(dfs['authors'][['AuthorID','Name']], on='AuthorID')
      .groupby(['AuthorID','Name'])['Revenue'].sum()
      .reset_index()
      .sort_values('Revenue', ascending=False)
)

# KPI-3: виручка по жанрах
genre_rev = book_rev.groupby('Genre')['Revenue'].sum().sort_values(ascending=False)

# KPI-4: статуси замовлень
status_counts = dfs['orders']['Status'].value_counts()

print("\n💰 Топ-3 книги по виручці:")
print(book_rev[['Title','Revenue']].head(3).to_string(index=False))
print("\n🏆 Топ-3 автори по виручці:")
print(author_rev[['Name','Revenue']].head(3).to_string(index=False))

# ─── 5. Збереження CSV ────────────────────────────────────────────────────
OUT = os.path.join(os.path.dirname(__file__), 'screenshots')
book_rev.to_csv(os.path.join(OUT, 'sales_report.csv'), index=False)
print("\n💾 sales_report.csv збережено")

# ─── 6. Графіки ───────────────────────────────────────────────────────────
import matplotlib.font_manager as _fm
_fm.fontManager.addfont('/Library/Fonts/Arial Unicode.ttf')
plt.rcParams['font.family'] = 'Arial Unicode MS'
sns.set_theme(style='whitegrid', palette='muted', font='Arial Unicode MS')
BLUE   = '#2563EB'
COLORS = ['#2563EB','#7C3AED','#059669','#DC2626','#D97706','#0891B2']

# Графік 1: Стовпчаста — виручка по книгах (топ-10)
fig, ax = plt.subplots(figsize=(12, 6))
top10 = book_rev.head(10)
bars = ax.barh(top10['Title'], top10['Revenue'], color=BLUE)
ax.invert_yaxis()
ax.set_xlabel('Виручка (грн)', fontsize=12)
ax.set_title('Топ-10 книг за виручкою', fontsize=14, fontweight='bold')
ax.xaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'{x:,.0f}'))
for bar in bars:
    w = bar.get_width()
    ax.text(w + 50, bar.get_y() + bar.get_height()/2,
            f'{w:,.0f}', va='center', fontsize=9)
plt.tight_layout()
plt.savefig(f'{OUT}/chart1_book_revenue.png', dpi=150, bbox_inches='tight')
plt.close()
print("📊 chart1_book_revenue.png")

# Графік 2: Кругова — виручка по жанрах
fig, ax = plt.subplots(figsize=(8, 8))
wedges, texts, autotexts = ax.pie(
    genre_rev.values,
    labels=genre_rev.index,
    autopct='%1.1f%%',
    colors=COLORS[:len(genre_rev)],
    startangle=140,
    pctdistance=0.82
)
for t in autotexts:
    t.set_fontsize(10)
ax.set_title('Виручка за жанрами', fontsize=14, fontweight='bold')
plt.tight_layout()
plt.savefig(f'{OUT}/chart2_genre_pie.png', dpi=150, bbox_inches='tight')
plt.close()
print("📊 chart2_genre_pie.png")

# Графік 3: Стовпчаста — топ-автори
fig, ax = plt.subplots(figsize=(10, 5))
top_a = author_rev.head(8)
bars2 = ax.bar(top_a['Name'], top_a['Revenue'],
               color=[COLORS[i % len(COLORS)] for i in range(len(top_a))])
ax.set_xlabel('Автор', fontsize=12)
ax.set_ylabel('Виручка (грн)', fontsize=12)
ax.set_title('Топ-авторів за виручкою від продажу книг', fontsize=14, fontweight='bold')
ax.yaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'{x:,.0f}'))
plt.xticks(rotation=30, ha='right')
for bar in bars2:
    h = bar.get_height()
    ax.text(bar.get_x() + bar.get_width()/2, h + 30,
            f'{h:,.0f}', ha='center', va='bottom', fontsize=9)
plt.tight_layout()
plt.savefig(f'{OUT}/chart3_author_revenue.png', dpi=150, bbox_inches='tight')
plt.close()
print("📊 chart3_author_revenue.png")

# Графік 4: Статуси замовлень
fig, ax = plt.subplots(figsize=(7, 5))
status_colors = {'New':'#2563EB','InProgress':'#D97706',
                 'Completed':'#059669','Canceled':'#DC2626'}
colors_list = [status_colors.get(s, BLUE) for s in status_counts.index]
bars3 = ax.bar(status_counts.index, status_counts.values, color=colors_list)
ax.set_xlabel('Статус', fontsize=12)
ax.set_ylabel('Кількість замовлень', fontsize=12)
ax.set_title('Розподіл замовлень за статусом', fontsize=14, fontweight='bold')
for bar in bars3:
    h = bar.get_height()
    ax.text(bar.get_x() + bar.get_width()/2, h + 0.1,
            str(int(h)), ha='center', va='bottom', fontsize=11, fontweight='bold')
plt.tight_layout()
plt.savefig(f'{OUT}/chart4_order_status.png', dpi=150, bbox_inches='tight')
plt.close()
print("📊 chart4_order_status.png")

conn.close()
print("\n✅ ETL завершено. Файли збережені в screenshots/")
