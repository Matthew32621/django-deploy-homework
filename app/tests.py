from django.test import SimpleTestCase
from django.urls import reverse


class IndexViewTests(SimpleTestCase):
    def test_index_returns_required_text(self):
        response = self.client.get(reverse("index"))
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.content.decode("utf-8"), "Python 开发部署实训作业")
