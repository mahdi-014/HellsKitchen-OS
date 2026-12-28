# Academic Bangla & Mixed-Language Document Guide

## 1. Already-Installed Unicode Bengali Fonts *(Zero Extra Downloads Needed!)*
| Font | Weights | Best For |
| :--- | :--- | :--- |
| **`Noto Sans Bengali`** | Regular, Bold | UI, slides, web, modern reports, Obsidian notes |
| **`Noto Serif Bengali`** | Regular, Bold | Academic theses, printed assignments, formal Bangla prose |

Both are **100% open-source Unicode fonts** — zero proprietary/unauthorized fonts needed.

## 2. ONLYOFFICE Desktop Editors (DOCX & PDF)
- **Mixed Bangla + English:** Use **`Noto Sans Bengali`** (modern) or **`Noto Serif Bengali`** (academic) for Bangla paragraphs, paired with `Inter` or standard sans/serif for English — always stick to **Unicode** (Avro outputs pure Unicode UTF-8!).
- **DOCX Compatibility:** `Noto Sans/Serif Bengali` shapes conjuncts cleanly in ONLYOFFICE; avoid legacy non-Unicode encodings (Bijoy ASCII) so documents open accurately everywhere.
- **PDF Export:** Use **File → Save As → PDF**. Always open the exported PDF afterward and zoom into conjuncts (`ক্ষ জ্ঞ ত্র শ্র ঙ্ক ঙ্গ ণ্ড ন্দ দ্ধ ষ্ট`) to confirm glyph shaping and embedding look sharp.

## 3. Obsidian Markdown Notes
- Pure UTF-8 Markdown supports mixed Bangla + English seamlessly (`বাংলা English Python C++ ১২৩৪৫৬৭৮৯০`).
- Default font fallback automatically picks **`Noto Sans Bengali`** for Bangla glyphs while keeping English headings/body crisp!
