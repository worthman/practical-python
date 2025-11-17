# 个人博客项目

基于Flask框架开发的个人博客系统，支持文章管理、用户认证、分类标签等功能。

## 功能特性

- 文章发布、编辑、删除
- 文章分类和标签管理
- 用户注册、登录、注销
- 响应式设计
- 支持Markdown编辑
- 分页显示
- 搜索功能

## 技术栈

- **后端**: Flask, SQLAlchemy, Flask-Login
- **数据库**: SQLite (开发), MySQL (生产)
- **前端**: HTML5, CSS3, Bootstrap
- **模板引擎**: Jinja2
- **部署**: Gunicorn, Nginx

## 安装和运行

### 1. 创建虚拟环境
```bash
python -m venv venv
source venv/bin/activate  # Linux/Mac
# 或
venv\Scripts\activate  # Windows
```

### 2. 安装依赖
```bash
pip install -r requirements.txt
```

### 3. 初始化数据库
```bash
flask db init
flask db migrate -m "Initial migration"
flask db upgrade
```

### 4. 运行应用
```bash
flask run
```

### 5. 访问应用
打开浏览器访问: http://localhost:5000

## 项目结构

```
├── app/
│   ├── __init__.py          # 应用初始化
│   ├── models.py            # 数据库模型
│   ├── routes.py            # 路由和视图函数
│   ├── forms.py             # WTForms表单
│   ├── templates/           # HTML模板
│   │   ├── base.html        # 基础模板
│   │   ├── index.html       # 首页
│   │   ├── post.html        # 文章详情
│   │   ├── login.html       # 登录页面
│   │   └── register.html    # 注册页面
│   └── static/              # 静态文件
│       ├── css/
│       ├── js/
│       └── images/
├── migrations/              # 数据库迁移文件
├── config.py                # 配置文件
├── .env                     # 环境变量
├── requirements.txt         # Python依赖
└── run.py                   # 应用入口
```

## 部署

### 使用Gunicorn
```bash
gunicorn -w 4 -b 0.0.0.0:8000 app:app
```

### 使用Nginx反向代理
配置Nginx将请求转发到Gunicorn。

## 开发计划

- [x] 基础项目结构
- [x] 数据库模型设计
- [x] 用户认证系统
- [x] 文章CRUD功能
- [x] 分类和标签系统
- [ ] 评论功能
- [ ] 搜索功能
- [ ] 文件上传
- [ ] 主题切换
- [ ] 数据备份

## 许可证

MIT License