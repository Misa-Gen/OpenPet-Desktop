import json
import tempfile
import unittest
import sys
from pathlib import Path
from PIL import Image, ImageDraw, features

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"scripts"))
import check_assets as check
from split_sheet import split


class PackTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.work = Path(self.tmp.name)
        self.root = self.work/"assets"
        self.idle = self.root/"idle"
        self.idle.mkdir(parents=True)
        self.source = self.idle/"000.png"
        self.cfg = json.loads((ROOT/"config/pet_config.example.json").read_text(encoding="utf-8"))
        self.pic = Image.new("RGBA",(192,208))
        ImageDraw.Draw(self.pic).ellipse((25,20,159,181), fill="#ffa63c")
        self.pic.save(self.source)

    def validate(self, stage=None):
        path = self.work/"pet_config.json"
        path.write_text(json.dumps(self.cfg),encoding="utf-8")
        return check.pack(path,self.root,stage)

    def test_single(self):
        self.cfg["animation"]["mode"] = "static"
        self.validate(self.work)
        manifest = json.loads((self.work/"pack.json").read_text(encoding="utf-8"))
        self.assertEqual(list(manifest["clips"]),["idle"])

    def test_static_omits_unused_frames(self):
        self.cfg["animation"]["mode"] = "static"
        self.pic.save(self.idle/"001.png")
        self.validate(self.work)
        self.assertEqual([p.name for p in (self.work/"frames/idle").glob("*.png")], ["000.png"])

    def test_required(self):
        self.source.unlink()
        with self.assertRaisesRegex(check.Problem,"必填"):
            self.validate()

    def test_gap(self):
        self.pic.save(self.idle/"002.png")
        with self.assertRaisesRegex(check.Problem,"001"):
            self.validate()

    def test_sizes(self):
        self.pic.resize((100,100)).save(self.source)
        with self.assertRaisesRegex(check.Problem,"192×208"):
            self.validate()

    def test_invalid_alpha(self):
        for alpha in (0,255):
            Image.new("RGBA",self.pic.size,(255,255,255,alpha)).save(self.source)
            with self.assertRaisesRegex(check.Problem,"透明"):
                self.validate()

    def test_corrupt(self):
        self.source.write_bytes(b"bad data")
        with self.assertRaisesRegex(check.Problem,"idle"):
            self.validate()

    def test_path(self):
        for name in ["../escape","/other",r"D:\other","assets/../../other"]:
            self.cfg["actions"]["idle"]["directory"] = name
            with self.assertRaises(check.Problem):
                self.validate()

    def test_probability(self):
        self.cfg["movement"]["pauseProbability"] = 1.5
        with self.assertRaisesRegex(check.Problem,"pauseProbability"):
            self.validate()

    def test_bad_reference(self):
        self.cfg["interaction"]["drag"] = "missing"
        with self.assertRaisesRegex(check.Problem,"missing"):
            self.validate()

    def test_animated(self):
        for ext in (["gif","webp"] if features.check("webp") else ["gif"]):
            self.source.unlink()
            self.source = self.idle/("000."+ext)
            second = Image.new("RGBA",self.pic.size)
            ImageDraw.Draw(second).rectangle((15,15,100,180),fill="green")
            self.pic.save(self.source,save_all=True,append_images=[second],duration=[120,350],loop=0)
            self.cfg["actions"]["idle"].pop("fps",None)
            self.validate(self.work)
            frames = json.loads((self.work/"pack.json").read_text(encoding="utf-8"))["clips"]["idle"]
            self.assertEqual([f["seconds"] for f in frames],[0.12,0.35])

    def test_sheet(self):
        split(self.source,self.root/"jump",96,208,0,2)
        self.assertTrue((self.root/"jump/001.png").is_file())
        with self.assertRaises(check.Problem):
            split(self.source,self.root/"jump",96,208,0,2)

    def test_example(self):
        check.pack(check.DEMO/"pet_config.json",check.DEMO/"assets")
