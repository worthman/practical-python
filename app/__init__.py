'''
Author: 'renth3' renth3@asiainfo.com
Date: 2025-11-14 16:28:09
LastEditors: 'renth3' renth3@asiainfo.com
LastEditTime: 2025-11-14 16:28:53
FilePath: \practical-python\app\__init__.py
Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
'''
from flask import Flask
from flask_sqlalchemy import SQLAlchemy
from flask_login import LoginManager
from flask_migrate import Migrate
from config import Config

db = SQLAlchemy()
login = LoginManager()
migrate = Migrate()

def create_app(config_class=Config):
    app = Flask(__name__)
    app.config.from_object(config_class)
    
    # 初始化扩展
    db.init_app(app)
    login.init_app(app)
    migrate.init_app(app, db)
    
    # 配置登录管理器
    login.login_view = 'auth.login'
    login.login_message = '请先登录以访问此页面。'
    
    # 注册蓝图
    from app.main import bp as main_bp
    app.register_blueprint(main_bp)
    
    from app.auth import bp as auth_bp
    app.register_blueprint(auth_bp, url_prefix='/auth')
    
    from app.posts import bp as posts_bp
    app.register_blueprint(posts_bp, url_prefix='/posts')
    
    return app

from app import models