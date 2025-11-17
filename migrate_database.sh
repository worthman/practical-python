#!/bin/bash

# 数据库迁移和初始化脚本
set -e

echo "开始数据库迁移和初始化..."

# 1. 创建数据库目录
echo "创建数据库目录..."
sudo mkdir -p /var/www/flask_blog/data
sudo chown -R $USER:$USER /var/www/flask_blog/data

# 2. 备份现有数据库（如果存在）
if [ -f "/var/www/flask_blog/data/app.db" ]; then
    echo "备份现有数据库..."
    cp /var/www/flask_blog/data/app.db /var/www/flask_blog/data/app.db.backup.$(date +%Y%m%d_%H%M%S)
fi

# 3. 设置环境变量
echo "设置环境变量..."
export FLASK_APP=/var/www/flask_blog/start.py
export FLASK_ENV=production
export DATABASE_URL=sqlite:////var/www/flask_blog/data/app.db

# 4. 进入项目目录
cd /var/www/flask_blog

# 5. 激活虚拟环境
echo "激活虚拟环境..."
source venv/bin/activate

# 6. 安装依赖
echo "安装Python依赖..."
pip install -r requirements.txt

# 7. 初始化数据库
echo "初始化数据库..."
python init_db.py

# 8. 创建管理员账户（如果不存在）
echo "检查管理员账户..."
python -c "
import sys
sys.path.insert(0, '/var/www/flask_blog')
from app import create_app, db
from app.models import User
from werkzeug.security import generate_password_hash

app = create_app()
with app.app_context():
    admin = User.query.filter_by(username='admin').first()
    if not admin:
        print('创建管理员账户...')
        admin = User(
            username='admin',
            email='admin@example.com',
            password_hash=generate_password_hash('admin123'),
            is_admin=True
        )
        db.session.add(admin)
        db.session.commit()
        print('管理员账户创建成功！')
        print('用户名: admin')
        print('密码: admin123')
        print('请及时修改默认密码！')
    else:
        print('管理员账户已存在，跳过创建。')
"

# 9. 设置文件权限
echo "设置文件权限..."
sudo chown -R www-data:www-data /var/www/flask_blog/data
sudo chmod -R 755 /var/www/flask_blog/data

# 10. 创建必要的上传目录
echo "创建上传目录..."
mkdir -p /var/www/flask_blog/uploads
mkdir -p /var/www/flask_blog/static/images
sudo chown -R www-data:www-data /var/www/flask_blog/uploads
sudo chown -R www-data:www-data /var/www/flask_blog/static/images
sudo chmod -R 755 /var/www/flask_blog/uploads
sudo chmod -R 755 /var/www/flask_blog/static/images

echo "数据库迁移完成！"
echo ""
echo "数据库文件位置: /var/www/flask_blog/data/app.db"
echo "管理员账户: admin (密码: admin123)"
echo "请及时修改默认密码！"