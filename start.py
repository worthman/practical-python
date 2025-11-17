'''
Author: 'renth3' renth3@asiainfo.com
Date: 2025-11-14 17:08:20
LastEditors: 'renth3' renth3@asiainfo.com
LastEditTime: 2025-11-14 17:08:49
FilePath: \practical-python\start.py
Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
'''
# 简单的启动脚本，用于测试和开发

from app import create_app, db
from app.models import User, Post, Category, Tag

app = create_app()

if __name__ == '__main__':
    # 确保数据库表存在
    with app.app_context():
        db.create_all()
        
        # 检查是否有用户，如果没有则创建默认用户
        if not User.query.first():
            print("正在初始化数据库...")
            # 这里可以调用 init_db.py 的逻辑
            
    print("启动 Flask 应用...")
    print("访问 http://localhost:5000 查看博客")
    print("管理员用户名: admin, 密码: admin123")
    
    app.run(debug=True, host='0.0.0.0', port=5000)