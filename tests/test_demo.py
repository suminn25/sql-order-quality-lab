import unittest
from demo import connect, sql


class OrderTests(unittest.TestCase):
    def setUp(self):
        self.db = connect()
        self.addCleanup(self.db.close)

    def test_revenue(self):
        self.assertEqual(self.db.execute('SELECT count(*), sum(amount) FROM paid').fetchone(), (8,89000))

    def test_quarantine(self):
        self.assertEqual(self.db.execute("SELECT count(*) FROM audited WHERE quality!='valid'").fetchone()[0],5)

    def test_retention(self):
        rows = self.db.execute(sql('05_retention.sql'), {'last_month':'2026-03'}).fetchall()
        self.assertEqual(rows, [('2026-01',2,1,50.0), ('2026-02',1,1,100.0), ('2026-03',1,None,None)])

    def test_year_boundary(self):
        self.db.execute("INSERT INTO raw_orders VALUES ('Z1','A','2025-12-20',100,'paid')")
        self.assertEqual(self.db.execute(sql('05_retention.sql'), {'last_month':'2026-03'}).fetchone()[3],100)

    def test_zero(self):
        self.db.execute("INSERT INTO raw_orders VALUES ('Z1','Z','2025-10-20',100,'paid')")
        self.assertEqual(self.db.execute(sql('05_retention.sql'), {'last_month':'2026-03'}).fetchone()[3],0)
