FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

WORKDIR /app

# 先安装依赖，充分利用 Docker 构建缓存
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

# 在容器构建阶段收集静态文件
RUN python manage.py collectstatic --noinput

EXPOSE 8000

# 生产环境使用 gunicorn，并绑定 0.0.0.0 以便容器外访问
CMD ["gunicorn", "mysite.wsgi:application", "--bind", "0.0.0.0:8000"]
