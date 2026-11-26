# Crea prompts_crc_adenoma.json = prompts CRC100K + una clase "colorectal adenoma"
import json
src = "crc100k_prompts_all_per_class.json"
dst = "prompts_crc_adenoma.json"
d = json.load(open(src, encoding="utf-8"))
block = d if "classnames" in d else d[list(d.keys())[0]]
cn = block["classnames"]
cn["colorectal adenoma"] = [
    "colorectal adenoma",
    "tubular adenoma",
    "tubulovillous adenoma",
    "adenomatous epithelium with low-grade dysplasia",
    "colonic adenoma with dysplasia",
]
json.dump(d, open(dst, "w", encoding="utf-8"), indent=2, ensure_ascii=False)
print("Clases:", list(cn.keys()))
print("Guardado en", dst)