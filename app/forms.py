'''
Author: 'renth3' renth3@asiainfo.com
Date: 2025-11-14 16:31:13
LastEditors: 'renth3' renth3@asiainfo.com
LastEditTime: 2025-11-14 16:37:12
FilePath: \practical-python\app\forms.py
Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
'''
from flask_wtf import FlaskForm
from wtforms import StringField, TextAreaField, PasswordField, BooleanField, SubmitField, SelectMultipleField
from wtforms.validators import DataRequired, Email, EqualTo, Length, ValidationError
from app.models import User

class LoginForm(FlaskForm):
    username = StringField('用户名', validators=[DataRequired()])
    password = PasswordField('密码', validators=[DataRequired()])
    remember_me = BooleanField('记住我')
    submit = SubmitField('登录')

class RegistrationForm(FlaskForm):
    username = StringField('用户名', validators=[DataRequired(), Length(min=4, max=20)])
    email = StringField('邮箱', validators=[DataRequired(), Email()])
    password = PasswordField('密码', validators=[DataRequired(), Length(min=6)])
    password2 = PasswordField('确认密码', validators=[DataRequired(), EqualTo('password')])
    submit = SubmitField('注册')
    
    def validate_username(self, username):
        user = User.query.filter_by(username=username.data).first()
        if user:
            raise ValidationError('该用户名已被使用。')
    
    def validate_email(self, email):
        user = User.query.filter_by(email=email.data).first()
        if user:
            raise ValidationError('该邮箱已被使用。')

class PostForm(FlaskForm):
    title = StringField('标题', validators=[DataRequired(), Length(max=100)])
    content = TextAreaField('内容', validators=[DataRequired()])
    summary = TextAreaField('摘要', validators=[Length(max=300)])
    category_id = StringField('分类')
    tags = StringField('标签（用逗号分隔）')
    is_published = BooleanField('发布')
    submit = SubmitField('保存')

class CategoryForm(FlaskForm):
    name = StringField('分类名称', validators=[DataRequired(), Length(max=50)])
    description = TextAreaField('描述', validators=[Length(max=200)])
    submit = SubmitField('保存')

class TagForm(FlaskForm):
    name = StringField('标签名称', validators=[DataRequired(), Length(max=50)])
    submit = SubmitField('保存')

class SearchForm(FlaskForm):
    q = StringField('搜索', validators=[DataRequired(), Length(max=100)])
    submit = SubmitField('搜索')