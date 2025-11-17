# 初始化数据库脚本

from app import create_app, db
from app.models import User, Category, Tag, Post
from datetime import datetime

app = create_app()

def init_db():
    with app.app_context():
        # 创建所有表
        db.create_all()
        
        # 创建默认管理员用户
        admin = User.query.filter_by(username='admin').first()
        if not admin:
            admin = User(username='admin', email='admin@example.com')
            admin.set_password('admin123')
            db.session.add(admin)
            
            # 创建默认分类
            tech_category = Category(name='技术', description='技术相关文章')
            life_category = Category(name='生活', description='生活感悟和随笔')
            db.session.add(tech_category)
            db.session.add(life_category)
            
            # 创建默认标签
            python_tag = Tag(name='Python')
            flask_tag = Tag(name='Flask')
            web_tag = Tag(name='Web开发')
            db.session.add(python_tag)
            db.session.add(flask_tag)
            db.session.add(web_tag)
            
            # 创建示例文章
            post1 = Post(
                title='欢迎来到我的博客',
                content='这是我的第一篇博客文章！\n\n这里将记录我的技术学习历程和生活感悟。希望这个博客能够帮助到有需要的朋友。\n\n博客功能包括：\n- 文章发布和管理\n- 分类和标签系统\n- 用户认证\n- 搜索功能\n- 响应式设计\n\n欢迎大家访问和交流！',
                summary='这是我的第一篇博客文章，介绍了博客的基本功能',
                user_id=1,
                category_id=1,
                is_published=True
            )
            post1.tags.extend([python_tag, flask_tag, web_tag])
            db.session.add(post1)
            
            post2 = Post(
                title='Flask框架学习心得',
                content='Flask是一个轻量级的Python Web框架，非常适合初学者学习Web开发。\n\n主要特点：\n1. 轻量级和灵活\n2. 易于学习和使用\n3. 丰富的扩展生态\n4. 适合小型到中型项目\n\n通过学习Flask，我掌握了Web开发的基本概念，包括路由、模板、表单处理等。',
                summary='分享学习Flask框架的经验和心得',
                user_id=1,
                category_id=1,
                is_published=True
            )
            post2.tags.extend([python_tag, flask_tag])
            db.session.add(post2)
            
            db.session.commit()
            print("数据库初始化完成！")
            print("管理员账号: admin")
            print("管理员密码: admin123")
            print("请及时修改默认密码！")
        else:
            print("数据库已存在，跳过初始化")

if __name__ == '__main__':
    init_db()