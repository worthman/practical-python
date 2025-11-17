'''
Author: 'renth3' renth3@asiainfo.com
Date: 2025-11-14 16:24:01
LastEditors: 'renth3' renth3@asiainfo.com
LastEditTime: 2025-11-14 16:24:54
FilePath: \practical-python\run.py
Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
'''
from app import app, db
from app.models import User, Post, Category, Tag

@app.shell_context_processor
def make_shell_context():
    return {'db': db, 'User': User, 'Post': Post, 'Category': Category, 'Tag': Tag}