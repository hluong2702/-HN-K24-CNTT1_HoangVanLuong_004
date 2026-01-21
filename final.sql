CREATE DATABASE final1;
USE final1;

CREATE TABLE Readers (
  reader_id INT PRIMARY KEY AUTO_INCREMENT,
  full_name VARCHAR(50) NOT NULL,
  email VARCHAR(50) NOT NULL UNIQUE,
  phone_number VARCHAR(20) NOT NULL,
  created_at DATE DEFAULT (CURRENT_DATE)
);

CREATE TABLE Membership_Details (
  card_number VARCHAR(50) PRIMARY KEY,
  reader_id INT NOT NULL UNIQUE,  -- mỗi reader 1 thẻ
  rank_membership ENUM('Standard','VIP') NOT NULL DEFAULT 'Standard',
  expiry_date DATE,
  citizen_id VARCHAR(50) NOT NULL UNIQUE,
  FOREIGN KEY (reader_id) REFERENCES Readers(reader_id)
    ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE Categories (
  category_id INT AUTO_INCREMENT PRIMARY KEY,
  category_name ENUM('IT','Kinh Te','Van Hoc','Ngoai Ngu','Lich Su') NOT NULL,
  description_categories TEXT
);

CREATE TABLE Books (
  book_id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(100) NOT NULL,
  author VARCHAR(100) NOT NULL,
  category_id INT NOT NULL,
  price INT NOT NULL CHECK (price > 0),
  stock_quantity INT NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
  FOREIGN KEY (category_id) REFERENCES Categories(category_id)
    ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE Loan_Records (
  loan_id INT PRIMARY KEY AUTO_INCREMENT,
  reader_id INT NOT NULL,
  book_id INT NOT NULL,
  borrow_date DATE NOT NULL,
  due_date DATE NOT NULL,
  return_date DATE NULL,
  FOREIGN KEY (reader_id) REFERENCES Readers(reader_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  FOREIGN KEY (book_id) REFERENCES Books(book_id)
    ON DELETE RESTRICT ON UPDATE CASCADE
);


INSERT INTO Readers(full_name, email, phone_number, created_at) VALUES
('Nguyen Van A', 'anv@gmail.com', '901234567', '2022-01-15'),
('Tran Thi B',  'btt@gmail.com', '912345678', '2022-05-20'),
('Le Van C',    'cle@yahoo.com', '922334455', '2023-02-10'),
('Pham Minh D', 'dpham@hotmail.com', '933445566', '2023-01-05'),
('Hoang Anh E', 'ehoang@gmail.com', '944556677', '2024-01-12');


INSERT INTO Membership_Details(card_number, reader_id, rank_membership, expiry_date, citizen_id) VALUES
('CARD-001', 1, 'Standard', '2025-01-15','123456789'),
('CARD-002', 2, 'VIP',      '2025-05-20','234567890'),
('CARD-003', 3, 'Standard', '2024-02-10','345678901'),
('CARD-004', 4, 'VIP',      '2025-11-05','456789012'),
('CARD-005', 5, 'Standard', '2026-01-12','567890123');

INSERT INTO Categories(category_name, description_categories) VALUES
('IT','Sách về công nghệ thông tin và lập trình'),
('Kinh Te','Sách kinh doanh, tài chính, khởi nghiệp'),
('Van Hoc','Tiểu thuyết, truyện ngắn, thơ'),
('Ngoai Ngu','Sách học tiếng Anh, Nhật, Hàn'),
('Lich Su','Sách nghiên cứu lịch sử, văn hóa');

INSERT INTO Books(title, author, category_id, price, stock_quantity) VALUES
('Clean Code',      'Robert C. Martin', 1, 450000, 10),
('Dac Nhan Tam',    'Dale Carnegie',    2, 150000, 50),
('Harry Potter',    'J.K. Rowling',     3, 250000, 5),
('IELTS Reading',   'Cambridge',        4, 180000, 0),
('Dai Viet Su Ky',  'Le Van Huu',       5, 300000, 20);

INSERT INTO Loan_Records(reader_id, book_id, borrow_date, due_date, return_date) VALUES
(1, 1, '2023-11-15', '2023-11-22', '2023-11-20'),
(2, 2, '2023-12-01', '2023-12-08', '2023-12-05'),
(1, 3, '2024-01-10', '2024-01-17', NULL),
(3, 4, '2023-05-20', '2023-05-27', NULL),
(4, 1, '2024-01-18', '2024-01-25', NULL);

-- 1) Gia hạn thêm 7 ngày cho due_date đối với các phiếu mượn thuộc danh mục 'Van Hoc' chưa trả
update Loan_Records lr
join Books b on r.book_id = b.book_id
join Categories c on b.category_id = c.category_id
SET lr.due_date = DATE_ADD(lr.due_date, interval 7 DAY)
where c.category_name = 'Van Hoc' and lr.return_date is null;

-- 2) Xóa hồ sơ mượn trả đã hoàn tất (return_date NOT NULL) và có ngày mượn trước tháng 10/2023
delete from Loan_Records
where return_date is not null and borrow_date < '2023-10-01';


-- Câu 1: DS sách (book_id, title, price) thuộc danh mục 'IT' và giá > 200000
select b.book_id, b.title, b.price
from Books b
join Categories c on b.category_id = c.category_id
where c.category_name = 'IT' and b.price > 200000;

-- Câu 2: độc giả đăng ký năm 2022 và email domain '@gmail.com'
select reader_id, full_name, email
from Readers
where year(created_at) = 2022 and email like '%@gmail.com';

-- Câu 3: Lấy từ cuốn thứ 3 đến thứ 7 (bỏ qua 2 cuốn đắt nhất), sắp xếp giảm dần theo giá
select book_id, title, price
from Books
order by price desc
limit 5 offset 3;


-- PHẦN 3: TRUY VẤN NÂNG CAO (FIXED)

-- Câu 1: Mã phiếu, Tên độc giả, Tên sách, Ngày mượn, Ngày trả - chỉ đơn chưa trả
select lr.loan_id,r.full_name,b.title,lr.borrow_date,lr.return_date
from Loan_Records lr
join Readers r on lr.reader_id = r.reader_id
join Books b on lr.book_id = b.book_id
where lr.return_date is null;

-- Câu 2: Tổng tồn kho từng danh mục, chỉ hiển thị tổng > 10
select c.category_name,sum(b.stock_quantity) as total_stock
from Categories c
join Books b on c.category_id = b.category_id
group by c.category_name
having sum(b.stock_quantity) > 10;

-- Câu 3: Độc giả VIP nhưng chưa từng mượn sách có giá > 300000
select r.full_name
from Readers r
join Membership_Details md on r.reader_id = md.reader_id
where md.rank_membership = 'VIP'
  and not exists (
    select 1
    from Loan_Records lr
    join Books b on lr.book_id = b.book_id
    where lr.reader_id = r.reader_id and b.price > 300000
  );

-- PHẦN 4: INDEX & VIEW (FIXED)
-- Câu 1: Composite Index
create index idx_loan_dates on Loan_Records(borrow_date, return_date);