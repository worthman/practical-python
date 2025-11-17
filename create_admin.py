'''
Author: 'renth3' renth3@asiainfo.com
Date: 2025-11-14 17:05:50
LastEditors: 'renth3' renth3@asiainfo.com
LastEditTime: 2025-11-14 17:06:18
FilePath: \practical-python\create_admin.py
Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
'''
# 创建管理员用户脚本

from app import create_app, db
from app.models import User

app = create_app()

def create_admin():
    with app.app_context():
        # 检查是否已存在管理员用户
        admin = User.query.filter_by(username='admin').first()
        if admin:
            print("管理员用户已存在")
            return
        
        # 创建管理员用户
        admin = User(username='admin', email='admin@example.com')
        admin.set_password('admin123')  # 请修改默认密码
        
        db.session.add(admin)
        db.session.commit()
        print("管理员用户创建成功")
        print("用户名: admin")
        print("密码: admin123")
        print("请及时修改默认密码！")

if __name__ == '__main__':
    create_admin()