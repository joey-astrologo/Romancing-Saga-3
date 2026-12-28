from functools import partial
import struct
import unittest

from tools.cartridge import SIZE
from tools.edit import CHECK
from tools.resources import archive, text
from tools.review import transaction, workshop


class Workshop(unittest.TestCase):
    def test_inverse(self):
        image = bytearray(SIZE)
        struct.pack_into("<HH",image,CHECK,65535-510,510)
        trial = transaction.patch(image,[(0,0,20)])
        self.assertEqual(sum(trial.cart)&65535,530)
        self.assertEqual(transaction.reverse(trial.cart,trial.edits),image)
        self.assertRaises(ValueError,transaction.reverse,image,trial.edits)
        for changes in ([],[(0,0,1),(0,0,2)],[(0,1,2)],[(1,0,0)],[(CHECK,0,1)],
                        [(0xD1061,0,1)],[(0xD0C21,0,1)],[(SIZE,0,2)],[(1,False,2)]):
            self.assertRaises(ValueError,transaction.patch,image,changes)
        image[3]=2
        self.assertRaisesRegex(ValueError,"checksum",transaction.patch,image,[(1,0,1)])

    def test_field_limit(self):
        u = archive.Unit("Orders",4,0,1,{"uses":1},None,(),"test")
        v,p,mask = workshop.changed(u,2)
        self.assertEqual((u.fields["uses"],v.fields["uses"],p,mask),(1,2,0,240))
        for n in (True,-1,0,10,256,"2"):
            self.assertRaises(ValueError,workshop.changed,u,n)

    def test_two_labels(self):
        a,b = text.JP[81],text.JP[0x20B0]
        def label(i,p,s):
            return archive.Unit("MenuStrings",i,p,p+len(text.encode_text(s)),
                                dict(tokens=[s]),partial(text.pack_message,mode="menu"),(),"test")
        p = text.FD+0xFA08
        rows = [label(0,p,a),label(1,p+1,b)]
        self.assertEqual(transaction.pair(rows,[b,a]),(p+2,text.encode_text(b+a)))
        for args in ([b,b],[a,b],[a,a],[a+a,b],["",a],["?",a],[a]):
            self.assertRaises(ValueError,transaction.pair,rows,args)
        for bad in (label(2,p+1,b),label(1,p+2,b),label(1,p,b)):
            self.assertRaises(ValueError,transaction.pair,[rows[0],bad],[b,a])
