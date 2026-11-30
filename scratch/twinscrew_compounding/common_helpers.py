"""Common helper utilities for generating IEC 61131-3 Structured Text safely."""

def banner(title: str, subtitle: str = "") -> str:
    line = "=" * 88
    if subtitle:
        return (
            f"(* {line}\n"
            f"   {title}\n"
            f"   {subtitle}\n"
            f"   {line} *)\n"
        )
    return (
        f"(* {line}\n"
        f"   {title}\n"
        f"   {line} *)\n"
    )

def section_comment(text: str) -> str:
    return f"(* --- {text} --- *)\n"

def check_st_balance(code: str) -> dict:
    import re
    no_comments = re.sub(r'\(\*[\s\S]*?\*\)', ' ', code)
    clean_code = re.sub(r'\'[^\']*\'', "''", no_comments)
    return {
        "open_comments": code.count("(*"),
        "close_comments": code.count("*)"),
        "IF": len(re.findall(r'\b(?<!END_)(?<!ELS)IF\b', clean_code, re.IGNORECASE)),
        "END_IF": len(re.findall(r'\bEND_IF\b', clean_code, re.IGNORECASE)),
        "CASE": len(re.findall(r'\b(?<!END_)CASE\b', clean_code, re.IGNORECASE)),
        "END_CASE": len(re.findall(r'\bEND_CASE\b', clean_code, re.IGNORECASE)),
        "FOR": len(re.findall(r'\b(?<!END_)FOR\b', clean_code, re.IGNORECASE)),
        "END_FOR": len(re.findall(r'\bEND_FOR\b', clean_code, re.IGNORECASE)),
        "WHILE": len(re.findall(r'\b(?<!END_)WHILE\b', clean_code, re.IGNORECASE)),
        "END_WHILE": len(re.findall(r'\bEND_WHILE\b', clean_code, re.IGNORECASE)),
    }
