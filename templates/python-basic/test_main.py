import unittest
from main import greet


class TestMain(unittest.TestCase):
    def test_default_greet(self) -> None:
        self.assertIn("HellsKitchen OS", greet())


if __name__ == "__main__":
    unittest.main()
