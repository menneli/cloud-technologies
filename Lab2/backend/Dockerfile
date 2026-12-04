# ===== ХОРОШИЙ Dockerfile =====
# Зафиксированная версия базового образа (не latest) + slim-вариант
ARG PYTHON_IMAGE=python:3.12.8-slim-bookworm

# Стадия 1: builder (только установка зависимостей)
FROM ${PYTHON_IMAGE} AS builder
ENV PIP_NO_CACHE_DIR=1 PIP_DISABLE_PIP_VERSION_CHECK=1
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"
WORKDIR /build
# Сначала только requirements.txt: слой с зависимостями кешируется,
# пока requirements.txt не менялся
COPY requirements.txt .
RUN pip install -r requirements.txt

# Стадия 2: runtime (минимум)
FROM ${PYTHON_IMAGE}
ENV PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1 \
    PATH="/opt/venv/bin:$PATH"

# Отдельный непривилегированный пользователь
RUN groupadd --system app && useradd --system --gid app --no-create-home app

WORKDIR /app
# Готовое окружение из builder; компиляторов и кеша pip в итоговом образе нет
COPY --from=builder /opt/venv /opt/venv
# Код приложения последним слоем: он меняется чаще всего
COPY --chown=app:app main.py .

USER app
EXPOSE 8000

HEALTHCHECK --interval=15s --timeout=3s --start-period=20s --retries=3 \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/api/stations', timeout=2)" || exit 1

# exec-форма: сигналы доходят до uvicorn, корректная остановка
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
