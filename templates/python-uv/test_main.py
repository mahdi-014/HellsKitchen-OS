import unittest
from main import greet


class TestMain(unittest.TestCase):
    def test_greet(self) -> None:
        self.assertIn("uv", greet())


if __name__ == "__main__":
    unittest.main()
