# 用法：docker compose up -d --build（首次执行 up 时也会自动构建）
FROM python:3.9-slim

ENV TZ=Asia/Shanghai \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1

RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime \
    && echo "$TZ" > /etc/timezone

WORKDIR /app

# 先复制依赖清单安装，充分利用镜像层缓存
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# 复制 job.py、依赖模块以及 resources/config.ini 到工作目录
COPY src/main/python/ /app/

# 容器启动即运行 job.py
CMD ["python", "job.py"]
