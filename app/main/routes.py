from flask import Blueprint, render_template, request, current_app
from app.models import Post, Category, Tag
from app.forms import SearchForm

bp = Blueprint('main', __name__)

@bp.route('/')
@bp.route('/index')
def index():
    page = request.args.get('page', 1, type=int)
    posts = Post.query.filter_by(is_published=True).order_by(
        Post.timestamp.desc()).paginate(
            page=page, per_page=current_app.config['POSTS_PER_PAGE'],
            error_out=False)
    return render_template('index.html', title='首页', posts=posts)

@bp.route('/category/<int:category_id>')
def category(category_id):
    page = request.args.get('page', 1, type=int)
    category = Category.query.get_or_404(category_id)
    posts = Post.query.filter_by(category_id=category_id, is_published=True).order_by(
        Post.timestamp.desc()).paginate(
            page=page, per_page=current_app.config['POSTS_PER_PAGE'],
            error_out=False)
    return render_template('category.html', title=f'分类: {category.name}', 
                         posts=posts, category=category)

@bp.route('/tag/<int:tag_id>')
def tag(tag_id):
    page = request.args.get('page', 1, type=int)
    tag = Tag.query.get_or_404(tag_id)
    posts = tag.posts.filter_by(is_published=True).order_by(
        Post.timestamp.desc()).paginate(
            page=page, per_page=current_app.config['POSTS_PER_PAGE'],
            error_out=False)
    return render_template('tag.html', title=f'标签: {tag.name}', 
                         posts=posts, tag=tag)

@bp.route('/search')
def search():
    q = request.args.get('q', '')
    if not q:
        return render_template('search.html', title='搜索')
    
    page = request.args.get('page', 1, type=int)
    posts = Post.query.filter(
        Post.title.contains(q) | Post.content.contains(q),
        Post.is_published == True
    ).order_by(Post.timestamp.desc()).paginate(
        page=page, per_page=current_app.config['POSTS_PER_PAGE'],
        error_out=False)
    
    return render_template('search.html', title=f'搜索: {q}', 
                         posts=posts, query=q)