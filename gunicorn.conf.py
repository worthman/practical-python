# 部署配置文件
gunicorn.conf.py

# Gunicorn配置
bind = "127.0.0.1:8000"
workers = 4
worker_class = "sync"
worker_connections = 1000
max_requests = 1000
max_requests_jitter = 50
preload_app = True

# 日志配置
accesslog = "-"
errorlog = "-"
loglevel = "info"

# 进程名称
proc_name = "flask_blog"

# 超时设置
timeout = 30
keepalive = 2

# 安全设置
limit_request_line = 4096
limit_request_fields = 100
limit_request_field_size = 8190