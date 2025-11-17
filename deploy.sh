#!/bin/bash

# Flask博客项目部署脚本
# 适用于Ubuntu/Debian系统

# 更新系统
sudo apt update && sudo apt upgrade -y

# 安装必要软件
sudo apt install -y python3-pip python3-venv nginx git curl

# 创建项目目录
sudo mkdir -p /var/www/flask_blog
cd /var/www/flask_blog

# 克隆项目（假设代码在GitHub上）
# git clone https://github.com/yourusername/flask_blog.git .
# 或者直接上传项目文件

# 创建虚拟环境
python3 -m venv venv
source venv/bin/activate

# 安装依赖
pip install -r requirements.txt

# 创建数据库
export FLASK_APP=run.py
flask db upgrade

# 创建管理员用户（可选）
# python create_admin.py

# 配置Nginx
sudo cp nginx.conf /etc/nginx/sites-available/flask_blog
sudo ln -s /etc/nginx/sites-available/flask_blog /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx

# 创建systemd服务
sudo tee /etc/systemd/system/flask_blog.service > /dev/null <<EOF
[Unit]
Description=Flask Blog Application
After=network.target

[Service]
User=www-data
Group=www-data
WorkingDirectory=/var/www/flask_blog
Environment="PATH=/var/www/flask_blog/venv/bin"
Environment="FLASK_APP=run.py"
ExecStart=/var/www/flask_blog/venv/bin/gunicorn -c gunicorn.conf.py run:app
Restart=always

[Install]
WantedBy=multi-user.target
EOF

# 重新加载systemd并启动服务
sudo systemctl daemon-reload
sudo systemctl enable flask_blog
sudo systemctl start flask_blog

# 配置防火墙（如果使用UFW）
sudo ufw allow 'Nginx Full'

# 设置文件权限
sudo chown -R www-data:www-data /var/www/flask_blog
sudo chmod -R 755 /var/www/flask_blog

echo "部署完成！请访问你的服务器IP或域名查看网站。"
echo "如果出现问题，请检查日志："
echo "应用日志: sudo journalctl -u flask_blog -f"
echo "Nginx日志: sudo tail -f /var/log/nginx/error.log"