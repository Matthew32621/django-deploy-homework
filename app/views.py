from django.http import HttpResponse


def index(request):
    """根路径视图：返回作业要求的固定文本。"""
    return HttpResponse("Python 开发部署实训作业")
