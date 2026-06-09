#!/usr/bin/env python3
"""
Convert Task Details HTML export to Excel.
Usage: python html_to_excel.py
Reads: Task Details[35941334] - 02 February 2026 - V1.0.0B3-Issues.html
Writes: Task_Details_35941334_02_Feb_2026_V1.0.0B3_Issues.xlsx
"""

import re
import os
from html import unescape

try:
    from bs4 import BeautifulSoup
except ImportError:
    import subprocess
    import sys
    subprocess.check_call([sys.executable, "-m", "pip", "install", "beautifulsoup4"])
    from bs4 import BeautifulSoup

try:
    from openpyxl import Workbook
    from openpyxl.styles import Font, Alignment, PatternFill, Border, Side
    from openpyxl.utils import get_column_letter
except ImportError:
    import subprocess
    import sys
    subprocess.check_call([sys.executable, "-m", "pip", "install", "openpyxl"])
    from openpyxl import Workbook
    from openpyxl.styles import Font, Alignment, PatternFill, Border, Side
    from openpyxl.utils import get_column_letter

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
HTML_FILE = os.path.join(SCRIPT_DIR, "Task Details[35941334] - 02 February 2026 - V1.0.0B3-Issues.html")
XLSX_FILE = os.path.join(SCRIPT_DIR, "Task_Details_35941334_02_Feb_2026_V1.0.0B3_Issues.xlsx")


def text_of(el):
    if el is None:
        return ""
    return unescape(el.get_text(separator=" ", strip=True)).replace("\n", " ").strip()


def parse_html():
    with open(HTML_FILE, "r", encoding="utf-8", errors="replace") as f:
        soup = BeautifulSoup(f.read(), "html.parser")

    # Main task title
    h2_main = soup.find("h2")
    main_title = text_of(h2_main) if h2_main else ""

    # Main Details table (first timeReport)
    main_table = soup.find("table", class_="timeReport")
    main_details = []
    if main_table:
        for tr in main_table.find_all("tr"):
            tds = tr.find_all("td")
            if len(tds) >= 2:
                main_details.append((text_of(tds[0]), text_of(tds[1])))

    # Activity overview table
    activity_rows = []
    overview = soup.find("table", class_="overview")
    if overview:
        for tr in overview.find_all("tr"):
            cells = [text_of(td) for td in tr.find_all("td")]
            if cells:
                activity_rows.append(cells)

    # Sub-tasks: each <li> contains h2 + optional <p> + table.timeReport
    sub_tasks = []
    for li in soup.find_all("li"):
        h2 = li.find("h2", style=re.compile("font-size"))
        if not h2:
            continue
        title = text_of(h2)
        desc_el = li.find("p")
        description = text_of(desc_el) if desc_el else ""

        table = li.find("table", class_="timeReport")
        row_data = {"Task ID & Title": title, "Description / Steps": description}
        if table:
            for tr in table.find_all("tr"):
                tds = tr.find_all("td")
                if len(tds) >= 2:
                    key, val = text_of(tds[0]), text_of(tds[1])
                    row_data[key] = val
        sub_tasks.append(row_data)

    return {
        "main_title": main_title,
        "main_details": main_details,
        "activity": activity_rows,
        "sub_tasks": sub_tasks,
    }


def write_excel(data):
    wb = Workbook()
    thin_border = Border(
        left=Side(style="thin"),
        right=Side(style="thin"),
        top=Side(style="thin"),
        bottom=Side(style="thin"),
    )
    header_fill = PatternFill(start_color="CCCCCC", end_color="CCCCCC", fill_type="solid")
    header_font = Font(bold=True)

    # Sheet 1: Main task info
    ws1 = wb.active
    ws1.title = "Main Task"
    ws1.append([data["main_title"]])
    ws1["A1"].font = Font(bold=True, size=12)
    ws1.append([])
    for label, value in data["main_details"]:
        ws1.append([label, value])
    for row in ws1.iter_rows(min_row=3, max_row=ws1.max_row, min_col=1, max_col=2):
        for cell in row:
            cell.border = thin_border
    ws1.column_dimensions["A"].width = 18
    ws1.column_dimensions["B"].width = 50

    # Sheet 2: Activity
    ws2 = wb.create_sheet("Activity", 1)
    if data["activity"]:
        for i, cells in enumerate(data["activity"]):
            ws2.append(cells)
            if i == 0:
                for c in range(1, len(cells) + 1):
                    ws2.cell(1, c).fill = header_fill
                    ws2.cell(1, c).font = header_font
            for c in range(1, len(cells) + 1):
                ws2.cell(i + 1, c).border = thin_border
        for c in range(1, ws2.max_column + 1):
            ws2.column_dimensions[get_column_letter(c)].width = 24

    # Sheet 3: Sub-tasks (flatten to columns)
    ws3 = wb.create_sheet("Sub Tasks", 2)
    if data["sub_tasks"]:
        # Collect all keys for header
        all_keys = []
        seen = set()
        for row in data["sub_tasks"]:
            for k in row:
                if k not in seen:
                    seen.add(k)
                    all_keys.append(k)
        ws3.append(all_keys)
        for c in range(1, len(all_keys) + 1):
            ws3.cell(1, c).fill = header_fill
            ws3.cell(1, c).font = header_font
            ws3.cell(1, c).border = thin_border
        for r, row in enumerate(data["sub_tasks"], start=2):
            for c, key in enumerate(all_keys, start=1):
                val = row.get(key, "")
                cell = ws3.cell(r, c, val)
                cell.border = thin_border
                cell.alignment = Alignment(wrap_text=True, vertical="top")
        ws3.column_dimensions["A"].width = 45
        ws3.column_dimensions["B"].width = 60
        for c in range(3, ws3.max_column + 1):
            ws3.column_dimensions[get_column_letter(c)].width = 18

    wb.save(XLSX_FILE)
    print(f"Saved: {XLSX_FILE}")


def main():
    if not os.path.isfile(HTML_FILE):
        print(f"HTML file not found: {HTML_FILE}")
        return 1
    data = parse_html()
    write_excel(data)
    return 0


if __name__ == "__main__":
    exit(main())
