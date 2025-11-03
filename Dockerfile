FROM python:3.10-slim-bullseye

# Системные зависимости для psycopg2 (PostgreSQL adapter)
RUN apt-get update && apt-get install -y \
    build-essential \
    libpq-dev \
    # Дополнительные зависимости для SSL, если нужны HTTPS запросы
    libssl-dev \
    # Очистка кэша apt
    && rm -rf /var/lib/apt/lists/*

ENV PYTHONDONTWRITEBYTECODE 1
ENV PYTHONUNBUFFERED 1

WORKDIR /app

# Установка зависимостей Python
COPY requirements.txt .
RUN pip install --upgrade pip
RUN pip install -r requirements.txt

# Копирование исходного кода
COPY . .

# Сбор статических файлов
RUN python manage.py collectstatic --noinput

# Создание отдельного пользователя 'appuser' для безопасности
RUN adduser --disabled-password --gecos '' appuser
RUN chown -R appuser:appuser /app
USER appuser

EXPOSE 8000

# Запуск Gunicorn
CMD ["gunicorn", "italia_bez_problem.wsgi:application", "--bind", "0.0.0.0:8000"]
