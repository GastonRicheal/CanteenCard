-- CanteenCard schema + seed. Loaded by postgres on first start
-- (docker-entrypoint-initdb.d). Runs only when the data volume is empty.

DROP TABLE IF EXISTS transactions, users CASCADE;

CREATE TABLE users (
    id       SERIAL PRIMARY KEY,
    username TEXT UNIQUE NOT NULL,
    password TEXT NOT NULL,
    role     TEXT NOT NULL,                 -- 'student' | 'cashier' | 'admin'
    balance  NUMERIC(8,2) NOT NULL DEFAULT 0
);

CREATE TABLE transactions (
    id         SERIAL PRIMARY KEY,
    kind       TEXT NOT NULL,               -- 'transfer' | 'topup'
    from_id    INTEGER REFERENCES users(id) ON DELETE CASCADE,
    to_id      INTEGER REFERENCES users(id) ON DELETE CASCADE,
    amount     NUMERIC(8,2) NOT NULL,
    message    TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT now()
);

-- admin (id 1), cashiers (ids 2..3)
INSERT INTO users (username,password,role,balance) VALUES ('admin','scrypt:32768:8:1$G28H0mszKVKsHwcY$393413f9c376d369a631a47e400259280be520fb7e9bdab83f73eca827cdd428ed24e4c6414962f2f01d2f7b3eefc73b191036c52ad1bba819723386138d9df9','admin',0);
INSERT INTO users (username,password,role,balance) VALUES ('cashier.wu','scrypt:32768:8:1$rV7JKWRlbDxREewR$ea0348a380a050d57c4b5f095305742ddf7fcef72cae3f4346786db16067e866fdca4892e6dfb67d3ee34ec0fc08bd93d849565693042a34d961667f44b366ae','cashier',0);
INSERT INTO users (username,password,role,balance) VALUES ('cashier.diaz','scrypt:32768:8:1$8Njr6nlin2CVA0MV$2f803e9976bdcae87f28a957701e301ad6d060546dfde10d25b8d98c8e4015449e6ceedf64dc26fb34a8e8953198e8b59bc3975494a55e0f55db5af69e7d98d9','cashier',0);

-- students (ids 4..15)
INSERT INTO users (username,password,role,balance) VALUES ('alice','scrypt:32768:8:1$EathCLNAeIHSVpA2$84a13b8864924aef4d735ffbe0ab8cde43c77e5f5c6f6e0ab31b44232cd1190d725b8b93b388e4afe18693d3c91e52c4056d48af2c8591f682b54c855b99871b','student',20.00);
INSERT INTO users (username,password,role,balance) VALUES ('bob','scrypt:32768:8:1$3RTlSvghraVMttnT$8f94764b41e37047e9c09e2657d268784a6b7a451979ae7ff1398e483cad86c6d76ea1ad305c9cc3a8cd65f021042ba71274f82d13c6443e58a9d5961992a9eb','student',12.50);
INSERT INTO users (username,password,role,balance) VALUES ('carol','scrypt:32768:8:1$ikqm0yOBqqxszGQ6$4e88f857b19c6280c1915d4df2f673dbeeea88da3d27c4ce3c52a1c76aadc28a367330c487772ba0daff44b98cb2cace94ecd714eb6140fd577aa6c0ef715ba2','student',31.00);
INSERT INTO users (username,password,role,balance) VALUES ('dave','scrypt:32768:8:1$7bAMMpP8OTL33pVU$b23d39a48d72d55a23c952672cc135108c55de7d45f34b7e5811a0abe3cd507bfe4a9bb6f65f95946253130da637b2ea6450eba8a2a9bd4bcdad64e016c763ff','student',8.20);
INSERT INTO users (username,password,role,balance) VALUES ('eve','scrypt:32768:8:1$k8wb5uouqo8t47wC$2e06208aca7e236fc7cdeec7bf271025e75c1e33e1f44da36ab00a6488fd30a9e3a91ba94099f1bce8f16b207230eda3a3b56d5609fa645f9d20d7d9ab961225','student',45.00);
INSERT INTO users (username,password,role,balance) VALUES ('frank','scrypt:32768:8:1$IGZQFewJtEUBfJis$6659484ea1d5259a711c58fb377012a36dc8cfa46a60bbfb33337fb900e9532a91d42388a5c033443bd6be16c06de46252455d6012396abcabc9e3261f20e80a','student',3.80);
INSERT INTO users (username,password,role,balance) VALUES ('grace','scrypt:32768:8:1$O4Dx3CFuYgXGZtm6$097270888c45a0985a82260c7259489444cceb099a3f23fbef6074cbec92408338533a615cfe38d178f91aec78c03ddeef2f4bfee39d45c4a2e9d2042d264dd3','student',17.40);
INSERT INTO users (username,password,role,balance) VALUES ('heidi','scrypt:32768:8:1$JRjzEiNSyCN1WlEY$b2a6b7dbc08e34f5af4989b22125df3a4086340cae654d7072206bcd11ec6e7b4f2a45ef67e35ad2caa152f4d42210ca7dd7b6c6fcb61186694aa58541c4899c','student',22.00);
INSERT INTO users (username,password,role,balance) VALUES ('ivan','scrypt:32768:8:1$kzrJmqqK2x0xVJki$36b1a76de1e60d6ca56f4827453526b9a78c3c902e42896acb9e0ba99cf30cb28f95c092418512edac28ddd538683f71f0a70b1fa94148fd701f454caae8d41a','student',9.90);
INSERT INTO users (username,password,role,balance) VALUES ('judy','scrypt:32768:8:1$1HI52QrOjur3nt3H$79d8ce4edfac80825f91a6785b2822c1c2a4614a92e40907428ed22c11a8173a9e55fb4b732cf8481337aeafa77005bc439f8a672cff54ebaaa6aa21004c4a44','student',60.00);
INSERT INTO users (username,password,role,balance) VALUES ('mallory','scrypt:32768:8:1$bv7AYCr4ENwKNvYH$50c27d6948ace88954346cc3e5a86f86ddc8d553cb9870bd141674a2cf55da7de44b406a694efe554d1542ccf36db66899943db283ca5e55c6ad6c32a9a537c6','student',14.30);
INSERT INTO users (username,password,role,balance) VALUES ('niaj','scrypt:32768:8:1$UdZzol8tcyVezqer$68c950f284aa940ac1a457bfe6e356cfeabdbd1a71a728162742a07d4ff380d52857a9d4f969c5a29ffe44a4fc181876c51849899e1465bdc2717c3c1490431d','student',27.75);

-- transactions (ids 1..25)
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',5,6,4.50,'Thanks for lunch!',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '1 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('topup',2,7,20.00,'Top-up at the desk',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '2 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',4,5,3.00,'Coffee',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '3 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('topup',3,8,15.00,'Top-up at the desk',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '4 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',9,10,6.20,'Pizza share',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '5 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',11,12,2.50,'Bubble tea',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '6 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('topup',2,13,30.00,'Top-up at the desk',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '7 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',14,15,5.00,'Sorry I was late',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '8 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',6,4,7.50,'Noodles on Tuesday',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '9 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',7,8,1.80,'Vending machine',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '10 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('topup',3,5,10.00,'Top-up at the desk',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '11 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',10,11,9.00,'Birthday cake, my part',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '12 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',12,13,4.00,'Dumplings',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '13 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('topup',2,9,5.00,'Top-up at the desk',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '14 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',13,14,12.00,'Group dinner',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '15 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',15,6,3.30,'Sandwich',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '16 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('topup',3,10,25.00,'Top-up at the desk',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '17 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',8,9,2.00,'You forgot your card again',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '18 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',5,7,6.50,'Hot pot',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '19 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('topup',2,15,20.00,'Top-up at the desk',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '20 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',11,5,1.50,'Tea',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '21 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',6,10,8.00,'Salad and dessert',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '22 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('topup',3,12,10.00,'Top-up at the desk',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '23 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',14,13,4.20,'Thanks for yesterday',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '24 days');
INSERT INTO transactions (kind,from_id,to_id,amount,message,created_at) VALUES ('transfer',9,11,3.00,'Breakfast',TIMESTAMP '2026-11-02 12:00:00' + INTERVAL '25 days');
