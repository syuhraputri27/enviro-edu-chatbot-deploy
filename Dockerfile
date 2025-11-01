# Dockerfile

# --- STAGE 1: BUILDER (Untuk menginstal dependensi) ---
# Menggunakan image yang lebih lengkap untuk instalasi
FROM python:3.10-slim AS builder 

WORKDIR /install

# Salin requirements.txt dan instal semua paket ke /install
COPY requirements.txt .
# --target: menginstal packages ke lokasi spesifik, memfasilitasi transfer
RUN pip install --no-cache-dir --target=/install -r requirements.txt

# ✅ Tambahkan langkah ini untuk preload model biar tidak download ulang di Railway
RUN python -c "from sentence_transformers import SentenceTransformer; SentenceTransformer('paraphrase-MiniLM-L3-v2')"


# --- STAGE 2: PRODUCTION (Image Akhir yang Ringan) ---
# Menggunakan image yang bersih dan ringan
FROM python:3.10-slim

# Salin packages yang sudah terinstal dari stage 'builder'
COPY --from=builder /install /usr/local/lib/python3.10/site-packages/

# Salin kode aplikasi (app.py, templates, static, dll.)
WORKDIR /app
COPY . .

# Konfigurasi Flask dan Gunicorn
ENV FLASK_APP=app.py
ENV PORT 8080 
# Port default Railway

# Perintah untuk menjalankan server produksi
CMD ["gunicorn", "--bind", "0.0.0.0:$PORT", "app:app"]