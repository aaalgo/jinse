"""Adapt Jinse's XeLaTeX layout commands for Pandoc's LaTeX reader."""

import re
import sys
from pathlib import Path


source = Path(sys.argv[1]).read_text(encoding="utf-8")
body = source.split("\n\\begin{document}", 1)[1].split(r"\end{document}", 1)[0]
body = re.sub(r"(?m)^\s*%[^\n]*", "", body)
body = re.sub(r"\\vspace\{[^}]*\}", "", body)
body = re.sub(r"\\ifdefined\\JinseMobile\b.*?\\fi\b", "", body, flags=re.DOTALL)
body = re.sub(
    r"\\begin\{center\}\s*\{\\songti\\jinsetitlesize\{\} (.*?)\\par\}"
    r"\s*\{\\zihao\{-4\} (.*?)\\par\}\s*\\end\{center\}",
    r"\\title{\1}\n\\author{\2}\n\\maketitle",
    body,
    count=1,
)

# Use standard LaTeX constructs that retain quotations and emphasis in HTML.
body = body.replace(r"\mdseries ", "").replace(r"\kaiquote", r"\emph")
body = re.sub(r"\{\\heiti ([^{}]*)\}", r"\\textbf{\1}", body)
body = body.replace("{kaiquotation}", "{quote}")
preamble = r"""
\newcommand{\epigraphquote}[3]{%
  \begin{quote}
  #1

  #2

  \hfill — #3
  \end{quote}
}
"""

# Preserve the order and numbering of the source bibliography.
keys = re.findall(r"\\bibitem\{([^}]+)\}", body)
numbers = {key: number for number, key in enumerate(keys, start=1)}
body = re.sub(
    r"\\cite\{([^}]+)\}",
    lambda match: rf"\hyperlink{{ref-{match[1]}}}{{[{numbers[match[1]]}]}}",
    body,
)
body = body.replace(r"\begin{thebibliography}{99}", r"\section*{参考文献}\begin{enumerate}")
body = body.replace(r"\end{thebibliography}", r"\end{enumerate}")
body = re.sub(
    r"\\bibitem\{([^}]+)\}[ \t]*(.*)",
    r"\\item \\hypertarget{ref-\1}{\2}",
    body,
)

print(preamble + "\n\\begin{document}\n" + body + "\n\\end{document}")
