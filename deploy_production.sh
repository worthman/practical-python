#!/bin/bash

# Flask博客项目部署脚本 - 适用于Ubuntu/Debian系统
# 作者: Python小白入门到上线项目

set -e  # 遇到错误时退出

echo "🚀 开始部署Flask博客项目..."

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 获取用户输入
echo -e "${YELLOW}请输入项目域名 (例如: blog.example.com):${NC}"
read DOMAIN_NAME

echo -e "${YELLOW}请输入项目目录 (默认: /var/www/flask_blog):${NC}"
read PROJECT_DIR
PROJECT_DIR=${PROJECT_DIR:-/var/www/flask_blog}

# 更新系统
echo -e "${GREEN}📦 更新系统包...${NC}"
apt update && apt upgrade -y

# 安装必要软件
echo -e "${GREEN}📦 安装必要软件...${NC}"
apt install -y python3-pip python3-venv nginx git curl wget unzip build-essential

# 创建项目目录
echo -e "${GREEN}📁 创建项目目录...${NC}"
mkdir -p $PROJECT_DIR
cd $PROJECT_DIR

# 复制当前项目文件到目标目录
echo -e "${GREEN}📁 复制项目文件...${NC}"
# 这里假设我们在项目目录中运行此脚本
cp -r $(pwd)/* $PROJECT_DIR/ 2>/dev/null || echo "请手动复制项目文件到 $PROJECT_DIR"

# 创建虚拟环境
echo -e "${GREEN}🐍 创建Python虚拟环境...${NC}"
python3 -m venv venv
source venv/bin/activate

# 安装依赖
echo -e "${GREEN}📦 安装Python依赖...${NC}"
pip install --upgrade pip
pip install -r requirements.txt

# 创建生产环境配置文件
echo -e "${GREEN}⚙️  配置生产环境...${NC}"
cp .env.production .env

# 生成安全的SECRET_KEY
SECRET_KEY=$(openssl rand -hex 32)
sed -i "s/your-very-secret-key-change-this-in-production/$SECRET_KEY/g" .env

# 初始化数据库
echo -e "${GREEN}🗄️  初始化数据库...${NC}"
export FLASK_APP=run.py
export FLASK_ENV=production
flask db upgrade || python init_db.py

# 创建管理员用户
echo -e "${YELLOW}创建管理员用户...${NC}"
python create_admin.py

# 配置Nginx
echo -e "${GREEN}🌐 配置Nginx...${NC}"
cat > /etc/nginx/sites-available/$DOMAIN_NAME <<EOF
server {
    listen 80;
    server_name $DOMAIN_NAME;
    
    # 日志配置
    access_log /var/log/nginx/$DOMAIN_NAME-access.log;
    error_log /var/log/nginx/$DOMAIN_NAME-error.log;
    
    # 客户端上传大小限制
    client_max_body_size 16M;
    
    # 静态文件处理
    location /static {
        alias $PROJECT_DIR/app/static;
        expires 30d;
        add_header Cache-Control "public, immutable";
        gzip_static on;
    }
    
    # 动态请求转发到Gunicorn
    location / {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        
        # 超时设置
        proxy_connect_timeout 30s;
        proxy_send_timeout 30s;
        proxy_read_timeout 30s;
    }
    
    # 安全头设置
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;
    add_header Referrer-Policy "strict-origin-when-cross-origin" always;
}
EOF

# 启用站点
ln -sf /etc/nginx/sites-available/$DOMAIN_NAME /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default

# 测试Nginx配置
nginx -t

# 重启Nginx
systemctl restart nginx
systemctl enable nginx

# 创建Systemd服务
echo -e "${GREEN}🔧 创建Systemd服务...${NC}"
cat > /etc/systemd/system/flask_blog.service <<EOF
[Unit]
Description=Flask Blog Application
After=network.target

[Service]
User=www-data
Group=www-data
WorkingDirectory=$PROJECT_DIR
Environment="PATH=$PROJECT_DIR/venv/bin"
Environment="FLASK_APP=run.py"
Environment="FLASK_ENV=production"
ExecStart=$PROJECT_DIR/venv/bin/gunicorn -c gunicorn.conf.py run:app
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

# 设置文件权限
echo -e "${GREEN}🔒 设置文件权限...${NC}"
chown -R www-data:www-data $PROJECT_DIR
chmod -R 755 $PROJECT_DIR

# 重新加载Systemd并启动服务
systemctl daemon-reload
systemctl enable flask_blog
systemctl start flask_blog

# 配置防火墙
echo -e "${GREEN}🔥 配置防火墙...${NC}"
if command -v ufw &> /dev/null; then
    ufw allow 'Nginx Full'
    ufw --force enable
fi

# 显示部署信息
echo -e "${GREEN}✅ 部署完成！${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}🌐 博客地址: http://$DOMAIN_NAME${NC}"
echo -e "${GREEN}📁 项目目录: $PROJECT_DIR${NC}"
echo -e "${GREEN}👤 管理员用户名: admin${NC}"
echo -e "${GREEN}🔑 管理员密码: admin123${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${YELLOW}📋 管理命令:${NC}"
echo -e "  查看应用状态: sudo systemctl status flask_blog"
echo -e "  重启应用: sudo systemctl restart flask_blog"
echo -e "  查看日志: sudo journalctl -u flask_blog -f"
echo -e "  查看Nginx日志: sudo tail -f /var/log/nginx/${DOMAIN_NAME}-error.log"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

# 检查服务状态
sleep 5
systemctl status flask_blog --no-pager -l

echo -e "${GREEN}🎉 部署脚本执行完成！${NC}"
echo -e "${YELLOW}如果服务未正常启动，请检查日志并手动调试${NC}"