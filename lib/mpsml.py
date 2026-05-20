import pandas as pd
import random
import os

# ===============================
# 1️⃣ VERİYİ YÜKLE (Desktop)
# ===============================
path = "/Users/berkantvurun/Desktop/cekilis_verisi.xlsx"

# ❗ df BURADA OLUŞTURULUYOR
df = pd.read_excel(path)

# ===============================
# 2️⃣ SADECE SAYISAL SÜTUNLAR
# ===============================
df = df.select_dtypes(include="number")

# 🎯 SADECE 1–60 ARASI ÇEKİLİŞ SAYILARI
df = df[(df >= 1) & (df <= 60)]

# ===============================
# 3️⃣ TÜM SAYILARI TEK DİZİYE İNDİR
# ===============================
numbers = df.values.flatten()
numbers = [int(x) for x in numbers if not pd.isna(x)]

# ===============================
# 4️⃣ FREKANS HESABI
# ===============================
freq = pd.Series(numbers).value_counts()

# ===============================
# 5️⃣ SAYI HAVUZLARI
# ===============================
hot_count = int(len(freq) * 0.2)
warm_count = int(len(freq) * 0.7)

hot = freq.head(hot_count).index.tolist()
warm = freq.iloc[hot_count:warm_count].index.tolist()

# Son 50 çekilişte çıkmayanlar → gecikmiş
last_n = df.tail(50).values.flatten()
last_n = [int(x) for x in last_n if not pd.isna(x)]

cold = list(set(numbers) - set(last_n))

# ===============================
# 6️⃣ KOLON ÜRETİCİ
# ===============================
def generate_column():
    while True:
        col = []

        col += random.sample(hot, min(2, len(hot)))
        col += random.sample(warm, min(3, len(warm)))

        # ❗ cold BOŞSA warm'DAN AL
        if len(cold) >= 1:
            col += random.sample(cold, 1)
        else:
            col += random.sample(warm, 1)

        col = sorted(set(col))

        if len(col) != 6:
            continue

        # Tek / çift kontrolü
        odd = sum(n % 2 for n in col)
        if odd not in [3, 4]:
            continue

        # Ardışık sayı kontrolü (max 1)
        consecutive = sum(1 for i in range(5) if col[i+1] - col[i] == 1)
        if consecutive > 1:
            continue

        return col


# ===============================
# 7️⃣ RİSK SKORU
# ===============================
def risk_score(col):
    score = 50

    odd = sum(n % 2 for n in col)
    if odd in [3, 4]:
        score -= 10

    if len(set(col) & set(hot)) >= 2:
        score -= 10

    if len(set(col) & set(cold)) == 1:
        score -= 10

    for i in range(5):
        if col[i+1] - col[i] == 1:
            score += 10

    return max(0, min(100, score))

# ===============================
# 8️⃣ ÇALIŞTIR
# ===============================
column = generate_column()
score = risk_score(column)

print("🎯 Haftalık Kolon:", column)
print("📈 Risk Skoru:", score)
