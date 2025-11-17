#!/bin/bash

# SSL证书配置和域名设置脚本
# 需要传入域名作为参数

set -e

if [ $# -eq 0 ]; then
    echo "请提供域名作为参数: ./setup_ssl.sh yourdomain.com"
    exit 1
fi

DOMAIN=$1
EMAIL="admin@$DOMAIN"  # 替换为你的邮箱

echo "开始配置SSL证书和域名..."

# 1. 安装Certbot
echo "安装Certbot..."
sudo apt update
sudo apt install -y certbot python3-certbot-nginx

# 2. 获取SSL证书
echo "申请SSL证书..."
sudo certbot certonly --nginx -d $DOMAIN --email $EMAIL --agree-tos --non-interactive

# 3. 配置Nginx SSL
echo "配置Nginx SSL..."
sudo tee /etc/nginx/sites-available/flask_blog_ssl > /dev/null <<EOF
server {
    listen 80;
    server_name $DOMAIN;
    return 301 https://\$server_name\$request_uri;
}

server {
    listen 443 ssl http2;
    server_name $DOMAIN;

    ssl_certificate /etc/letsencrypt/live/$DOMAIN/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/$DOMAIN/privkey.pem;
    
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers ECDHE-RSA-AES128-GCM-SHA256:ECDHE-RSA-AES256-GCM-SHA384:ECDHE-RSA-AES128-SHA256:ECDHE-RSA-AES256-SHA384;
    ssl_prefer_server_ciphers off;
    ssl_session_cache shared:SSL:10m;
    ssl_session_timeout 10m;

    client_max_body_size 20M;

    location / {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_set_header X-Forwarded-Port \$server_port;
    }

    location /static {
        alias /var/www/flask_blog/static;
        expires 30d;
        add_header Cache-Control "public, immutable";
    }

    location /uploads {
        alias /var/www/flask_blog/uploads;
        expires 30d;
        add_header Cache-Control "public, immutable";
    }
}
EOF

# 4. 启用SSL配置
sudo ln -sf /etc/nginx/sites-available/flask_blog_ssl /etc/nginx/sites-enabled/
sudo rm -f /etc/nginx/sites-enabled/flask_blog

# 5. 测试并重启Nginx
echo "测试Nginx配置..."
sudo nginx -t

echo "重启Nginx服务..."
sudo systemctl restart nginx

# 6. 设置自动续期
echo "设置SSL证书自动续期..."
echo "0 2 * * * /usr/bin/certbot renew --quiet --post-hook 'systemctl reload nginx'" | sudo tee -a /etc/crontab

echo "SSL证书配置完成！"
echo "你的网站现在可以通过 https://$DOMAIN 访问"
echo ""
echo "重要提示："
echo "1. 请确保域名 $DOMAIN 已正确解析到服务器IP"
echo "2. 检查防火墙是否开放80和443端口"
echo "3. 证书将在90天后自动续期"
echo ""
echo "防火墙配置命令："
echo "sudo ufw allow 80/tcp"
echo "sudo ufw allow 443/tcp"
echo "sudo ufw enable"