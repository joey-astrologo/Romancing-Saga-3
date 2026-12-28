import unittest
from english.bold import Font, collapse
from english.catalog import changes, template_width
from english.events import directory
from english.names import move, LEGACY, POOL, END


class Text(unittest.TestCase):
    def setUp(self):
        self.alphabet=[[" ",0,["."]],["A",2,[".#.","#.#","###","#.#"]],["I",1,["#","#"]]]
        self.font=Font(self.alphabet)

    def test_mask(self):
        self.assertEqual(self.font.widths,bytes((4,4,2)))
        self.assertEqual(self.font.masks[64+2*4:64+3*4],bytes.fromhex("00700020"))

    def test_seam(self):
        for count in range(1,49):
            text="A"*count
            cells=self.font.cells(text,(4*count+16)//16)
            self.assertEqual(list(collapse(self.font,cells)),[(0,["line",len(cells),text])])

    def test_invalid(self):
        for operation in (lambda:Font(self.alphabet+self.alphabet[:1]),
                          lambda:Font([[" ",0,["."]],["Q",1,["!!"]]]),
                          lambda:self.font.encode("O"),
                          lambda:self.font.read([255]),
                          lambda:self.font.cells("AAAA",1),
                          lambda:self.font.live("{quantity}","name",5),
                          lambda:self.font.live("{name}{name}","name",5),
                          lambda:self.font.live("{bogus}","bogus",5),
                          lambda:template_width(self.font,[1,"template",1,"item","A{item}"],[("AAAA","I")],0x801)):
            with self.assertRaises(ValueError):
                operation()

    def test_templates(self):
        self.assertEqual(self.font.live("A{item}","item",2),
                         [bytes((n,255,129,253,128)) for n in (80,81)])

    def test_edits(self):
        row=dict(event="401",offset=27,before="aaa",after="bbb",reason="sample",evidence="test")
        self.assertEqual(changes([row])[("401",27)],row)
        for items in ([row,row],[dict(row,event="C00")],[dict(row,reason="")],[dict(row,offset=-1)]):
            with self.assertRaises(ValueError):
                changes(items)

    def test_selector(self):
        row=(0xbff,0x61fffc,0x620000)
        self.assertEqual(directory([row])[-5:],bytes.fromhex("fcff610000"))
        for rows in ([row,row],[(3072,1,2)],[(2,0x558000,0x560001)],[(0,0x7e8000,0x7e8888)]):
            with self.assertRaises(ValueError):
                directory(rows)

    def test_fastrom_move(self):
        self.assertEqual(move(LEGACY,POOL),0x2f60de)
        self.assertEqual(move(END-1,POOL),0x2f74e4)
        for p in (LEGACY-1,END):
            with self.assertRaises(ValueError):
                move(p,POOL)
