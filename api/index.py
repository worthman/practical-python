import sys
import os
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app import create_app, db
from app.models import User, Post, Category, Tag
from werkzeug.security import generate_password_hash

# 创建Flask应用
app = create_app()

# 配置Vercel环境
app.config['SQLALCHEMY_DATABASE_URI'] = 'sqlite:///tmp/app.db'
app.config['SECRET_KEY'] = os.environ.get('SECRET_KEY', 'vercel-secret-key-for-flask-blog')

# 初始化数据库
with app.app_context():
    try:
        db.create_all()
        
        # 创建默认管理员用户
        admin = User.query.filter_by(username='admin').first()
        if not admin:
            admin = User(
                username='admin',
                email='admin@example.com',
                password_hash=generate_password_hash('admin123'),
                is_admin=True
            )
            db.session.add(admin)
            
            # 创建示例分类
            categories = ['技术', '生活', '旅行', '读书']
            for cat_name in categories:
                category = Category.query.filter_by(name=cat_name).first()
                if not category:
                    category = Category(name=cat_name)
                    db.session.add(category)
            
            # 创建示例标签
            tags = ['Python', 'Flask', 'Web开发', '编程', '教程']
            for tag_name in tags:
                tag = Tag.query.filter_by(name=tag_name).first()
                if not tag:
                    tag = Tag(name=tag_name)
                    db.session.add(tag)
            
            # 创建示例文章
            if not Post.query.first():
                post = Post(
                    title='欢迎来到我的个人博客',
                    content='''<p>这是我的第一篇博客文章！</p>
                    <p>这个博客使用Flask框架构建，部署在Vercel平台上。</p>
                    <p>主要功能包括：</p>
                    <ul>
                        <li>用户注册和登录</li>
                        <li>文章发布和管理</li>
                        <li>分类和标签系统</li>
                        <li>搜索功能</li>
                        <li>响应式设计</li>
                    </ul>
                    <p>感谢你的访问！</p>''',
                    summary='这是我的第一篇博客文章，介绍了博客的主要功能。',
                    author=admin,
                    category=Category.query.filter_by(name='技术').first()
                )
                
                # 添加标签
                python_tag = Tag.query.filter_by(name='Python').first()
                flask_tag = Tag.query.filter_by(name='Flask').first()
                if python_tag:
                    post.tags.append(python_tag)
                if flask_tag:
                    post.tags.append(flask_tag)
                
                db.session.add(post)
            
            db.session.commit()
            print("数据库初始化完成！")
    except Exception as e:
        print(f"数据库初始化错误: {e}")
        db.session.rollback()

# Vercel需要导出的应用
application = app