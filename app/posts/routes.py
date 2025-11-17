from flask import Blueprint, render_template, redirect, url_for, flash, request, abort
from flask_login import login_required, current_user
from app import db
from app.models import Post, Category, Tag
from app.forms import PostForm, CategoryForm, TagForm
from datetime import datetime

bp = Blueprint('posts', __name__)

@bp.route('/<int:post_id>')
def post_detail(post_id):
    post = Post.query.get_or_404(post_id)
    if not post.is_published and not current_user.is_authenticated:
        abort(404)
    
    # 增加浏览量
    post.view_count += 1
    db.session.commit()
    
    return render_template('posts/detail.html', title=post.title, post=post)

@bp.route('/create', methods=['GET', 'POST'])
@login_required
def create_post():
    form = PostForm()
    
    # 填充分类选项
    categories = Category.query.all()
    
    if form.validate_on_submit():
        post = Post(
            title=form.title.data,
            content=form.content.data,
            summary=form.summary.data,
            user_id=current_user.id,
            is_published=form.is_published.data
        )
        
        # 设置分类
        if form.category_id.data:
            category = Category.query.filter_by(name=form.category_id.data).first()
            if category:
                post.category_id = category.id
        
        # 处理标签
        if form.tags.data:
            tag_names = [tag.strip() for tag in form.tags.data.split(',')]
            for tag_name in tag_names:
                if tag_name:
                    tag = Tag.query.filter_by(name=tag_name).first()
                    if not tag:
                        tag = Tag(name=tag_name)
                        db.session.add(tag)
                    post.tags.append(tag)
        
        # 生成slug
        post.generate_slug()
        
        db.session.add(post)
        db.session.commit()
        
        flash('文章创建成功！', 'success')
        return redirect(url_for('posts.post_detail', post_id=post.id))
    
    return render_template('posts/create.html', title='创建文章', form=form, 
                         categories=categories)

@bp.route('/<int:post_id>/edit', methods=['GET', 'POST'])
@login_required
def edit_post(post_id):
    post = Post.query.get_or_404(post_id)
    
    if post.author != current_user:
        flash('您没有权限编辑此文章。', 'error')
        return redirect(url_for('posts.post_detail', post_id=post_id))
    
    form = PostForm()
    
    if form.validate_on_submit():
        post.title = form.title.data
        post.content = form.content.data
        post.summary = form.summary.data
        post.is_published = form.is_published.data
        post.updated_at = datetime.utcnow()
        
        # 更新分类
        if form.category_id.data:
            category = Category.query.filter_by(name=form.category_id.data).first()
            if category:
                post.category_id = category.id
        
        # 更新标签
        post.tags.clear()
        if form.tags.data:
            tag_names = [tag.strip() for tag in form.tags.data.split(',')]
            for tag_name in tag_names:
                if tag_name:
                    tag = Tag.query.filter_by(name=tag_name).first()
                    if not tag:
                        tag = Tag(name=tag_name)
                        db.session.add(tag)
                    post.tags.append(tag)
        
        db.session.commit()
        flash('文章更新成功！', 'success')
        return redirect(url_for('posts.post_detail', post_id=post.id))
    
    elif request.method == 'GET':
        form.title.data = post.title
        form.content.data = post.content
        form.summary.data = post.summary
        form.is_published.data = post.is_published
        if post.category:
            form.category_id.data = post.category.name
        if post.tags:
            form.tags.data = ', '.join([tag.name for tag in post.tags])
    
    categories = Category.query.all()
    return render_template('posts/edit.html', title='编辑文章', form=form, 
                         post=post, categories=categories)

@bp.route('/<int:post_id>/delete', methods=['POST'])
@login_required
def delete_post(post_id):
    post = Post.query.get_or_404(post_id)
    
    if post.author != current_user:
        flash('您没有权限删除此文章。', 'error')
        return redirect(url_for('posts.post_detail', post_id=post_id))
    
    db.session.delete(post)
    db.session.commit()
    flash('文章删除成功！', 'success')
    return redirect(url_for('main.index'))

# 分类管理
@bp.route('/categories')
def categories():
    categories = Category.query.all()
    return render_template('posts/categories.html', title='分类', categories=categories)

@bp.route('/category/create', methods=['GET', 'POST'])
@login_required
def create_category():
    form = CategoryForm()
    
    if form.validate_on_submit():
        category = Category(name=form.name.data, description=form.description.data)
        db.session.add(category)
        db.session.commit()
        flash('分类创建成功！', 'success')
        return redirect(url_for('posts.categories'))
    
    return render_template('posts/category_form.html', title='创建分类', form=form)

# 标签管理
@bp.route('/tags')
def tags():
    tags = Tag.query.all()
    return render_template('posts/tags.html', title='标签', tags=tags)