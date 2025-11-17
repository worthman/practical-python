#!/bin/bash

# Docker部署脚本
# 适用于支持Docker的云服务器

set -e

echo "🐳 开始Docker部署Flask博客项目..."

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 检查Docker是否安装
if ! command -v docker &> /dev/null; then
    echo -e "${RED}Docker未安装，请先安装Docker${NC}"
    echo "安装Docker: curl -fsSL https://get.docker.com | sh"
    exit 1
fi

# 检查Docker Compose是否安装
if ! command -v docker-compose &> /dev/null; then
    echo -e "${RED}Docker Compose未安装，请先安装Docker Compose${NC}"
    echo "安装Docker Compose: sudo curl -L \"https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)\" -o /usr/local/bin/docker-compose && sudo chmod +x /usr/local/bin/docker-compose"
    exit 1
fi

# 获取用户输入
echo -e "${YELLOW}请输入项目域名 (例如: blog.example.com):${NC}"
read DOMAIN_NAME

echo -e "${YELLOW}是否使用MySQL数据库? (y/n, 默认n):${NC}"
read USE_MYSQL

# 生成安全的SECRET_KEY
SECRET_KEY=$(openssl rand -hex 32)

# 配置环境变量
echo -e "${GREEN}⚙️  配置环境变量...${NC}"
cat > .env <<EOF
FLASK_ENV=production
FLASK_CONFIG=production
SECRET_KEY=$SECRET_KEY
DOMAIN_NAME=$DOMAIN_NAME
EOF

# 如果使用MySQL
if [[ $USE_MYSQL == "y" ]]; then
    echo -e "${GREEN}🗄️  配置MySQL数据库...${NC}"
    
    # 生成数据库密码
    MYSQL_ROOT_PASSWORD=$(openssl rand -hex 16)
    MYSQL_PASSWORD=$(openssl rand -hex 16)
    
    cat >> .env <<EOF
DATABASE_URL=mysql+pymysql://flask_user:$MYSQL_PASSWORD@db:3306/flask_blog
MYSQL_ROOT_PASSWORD=$MYSQL_ROOT_PASSWORD
MYSQL_DATABASE=flask_blog
MYSQL_USER=flask_user
MYSQL_PASSWORD=$MYSQL_PASSWORD
EOF
else
    echo -e "${GREEN}🗄️  使用SQLite数据库...${NC}"
    cat >> .env <<EOF
DATABASE_URL=sqlite:///app.db
EOF
fi

# 创建必要的目录
echo -e "${GREEN}📁 创建必要的目录...${NC}"
mkdir -p logs
mkdir -p app/static/uploads
mkdir -p ssl
mkdir -p backups

# 设置文件权限
chmod 755 logs
chmod 755 app/static/uploads
chmod 755 ssl
chmod 755 backups

# 构建和启动容器
echo -e "${GREEN}🐳 构建Docker镜像...${NC}"
docker-compose build

# 初始化数据库
echo -e "${GREEN}🗄️  初始化数据库...${NC}"
docker-compose run --rm web flask db upgrade || echo "数据库已存在或初始化失败"

# 创建管理员用户
echo -e "${YELLOW}创建管理员用户...${NC}"
docker-compose run --rm web python create_admin.py

# 启动服务
echo -e "${GREEN}🚀 启动Docker容器...${NC}"
docker-compose up -d

# 等待服务启动
echo -e "${YELLOW}等待服务启动...${NC}"
sleep 10

# 检查服务状态
if docker-compose ps | grep -q "Up"; then
    echo -e "${GREEN}✅ 服务启动成功！${NC}"
else
    echo -e "${RED}❌ 服务启动失败，请检查日志${NC}"
    docker-compose logs
    exit 1
fi

# 显示部署信息
echo -e "${GREEN}✅ Docker部署完成！${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}🌐 博客地址: http://localhost (或服务器IP)${NC}"
echo -e "${GREEN}👤 管理员用户名: admin${NC}"
echo -e "${GREEN}🔑 管理员密码: admin123${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${YELLOW}📋 Docker管理命令:${NC}"
echo -e "  查看状态: docker-compose ps"
echo -e "  查看日志: docker-compose logs -f"
echo -e "  停止服务: docker-compose down"
echo -e "  重启服务: docker-compose restart"
echo -e "  重新构建: docker-compose build --no-cache"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

# 创建备份脚本
echo -e "${GREEN}💾 创建备份脚本...${NC}"
cat > backup.sh <<EOF
#!/bin/bash
# Docker博客备份脚本

BACKUP_DIR="/var/backups/flask_blog"
DATE=\$(date +%Y%m%d_%H%M%S)

mkdir -p \$BACKUP_DIR

# 备份数据库
if [[ "$USE_MYSQL" == "y" ]]; then
    docker-compose exec -T db mysqldump -u root -p\$MYSQL_ROOT_PASSWORD flask_blog > \$BACKUP_DIR/flask_blog_db_\$DATE.sql
else
    docker-compose exec -T web cp app.db /tmp/app_\$DATE.db
    docker cp \$(docker-compose ps -q web):/tmp/app_\$DATE.db \$BACKUP_DIR/
fi

# 备份上传的文件
if [[ -d "app/static/uploads" ]]; then
    tar -czf \$BACKUP_DIR/uploads_\$DATE.tar.gz app/static/uploads
fi

# 备份环境配置
cp .env \$BACKUP_DIR/env_\$DATE.env

# 删除7天前的备份
find \$BACKUP_DIR -name "*.sql" -mtime +7 -delete
find \$BACKUP_DIR -name "*.db" -mtime +7 -delete
find \$BACKUP_DIR -name "*.tar.gz" -mtime +7 -delete
find \$BACKUP_DIR -name "*.env" -mtime +7 -delete

echo "备份完成: \$DATE"
EOF

chmod +x backup.sh

# 设置定时备份
echo "0 2 * * * $(pwd)/backup.sh" | crontab -

# 创建SSL证书获取脚本
echo -e "${GREEN}🔒 创建SSL证书获取脚本...${NC}"
cat > get_ssl.sh <<EOF
#!/bin/bash
# 获取Let's Encrypt SSL证书

if [[ -z "$DOMAIN_NAME" ]]; then
    echo "请先设置DOMAIN_NAME环境变量"
    exit 1
fi

# 停止nginx容器
docker-compose stop nginx

# 获取证书（使用standalone模式）
docker run --rm -p 80:80 -p 443:443 \
    -v $(pwd)/ssl:/etc/letsencrypt \
    -v $(pwd)/ssl:/var/lib/letsencrypt \
    certbot/certbot certonly --standalone \
    --email admin@$DOMAIN_NAME \
    --agree-tos --no-eff-email \
    -d $DOMAIN_NAME

# 更新nginx配置以使用SSL证书
cat > nginx.ssl.conf <<EOF
server {
    listen 80;
    server_name $DOMAIN_NAME;
    return 301 https://\$server_name\$request_uri;
}

server {
    listen 443 ssl http2;
    server_name $DOMAIN_NAME;
    
    ssl_certificate /etc/nginx/ssl/live/$DOMAIN_NAME/fullchain.pem;
    ssl_certificate_key /etc/nginx/ssl/live/$DOMAIN_NAME/privkey.pem;
    
    # SSL配置
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;
    ssl_prefer_server_ciphers on;
    
    # 其他配置与HTTP相同
    location /static {
        alias /usr/share/nginx/html/static;
        expires 30d;
        add_header Cache-Control "public, immutable";
        gzip_static on;
    }
    
    location / {
        proxy_pass http://flask_app;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_set_header X-Forwarded-Host \$server_name;
        
        proxy_connect_timeout 30s;
        proxy_send_timeout 30s;
        proxy_read_timeout 30s;
    }
}
EOF

# 复制证书到nginx容器
cp -r ssl nginx/

# 重启nginx容器
docker-compose up -d nginx

echo "SSL证书获取完成，证书将自动续期"
EOF

chmod +x get_ssl.sh

# 设置自动续期
echo "0 12 * * * $(pwd)/get_ssl.sh" | crontab -

echo -e "${GREEN}🎉 Docker部署脚本执行完成！${NC}"
echo -e "${YELLOW}如需获取SSL证书，请运行: ./get_ssl.sh${NC}"
echo -e "${YELLOW}如需备份数据，请运行: ./backup.sh${NC}"