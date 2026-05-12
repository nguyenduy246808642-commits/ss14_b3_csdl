-- Đầu vào
-- p_patient_id → mã bệnh nhân
-- p_medicine_id → mã thuốc
-- p_quantity → số lượng cấp phát

--  dùng tham số IN

-- Đầu ra
-- Thông báo trạng thái:
-- "Đã cấp phát thành công"
-- "Lỗi: Số lượng tồn kho không đủ"

--  dùng tham số OUT

-- Giải pháp xử lý
-- Áp dụng:
-- TRANSACTION
-- COMMIT
-- ROLLBACK
-- để đảm bảo tính Atomicity trong ACID

create database b3_ss14;
use b3_ss14;

create table medicine (
	medicine_id int primary key auto_increment,
	medicine_name varchar(255),
    stock int,
    price decimal(10, 2)
);

create table patients (
	patient_id int primary key auto_increment,
    patient_name varchar(100),
    debt decimal(10, 2)
);

insert into medicine(medicine_name, stock, price)
values
('Paracetamol', 50, 10000),
('Vitamin C', 5, 15000);

insert into patients(patient_name, debt)
values
('Nguyen Thi A', 0),
('Tran Thi B', 0);

delimiter $$
create procedure process_medicine(
	in p_patient_id int ,
    in p_medicine_id int , 
    in p_stock int,
    out p_message varchar(100)
)

begin
	declare v_stock int;
    declare v_price decimal(10, 2);
    
    select stock into v_stock
    from medicine
    where medicine_id = p_medicine_id;
    
    select price into v_price
    from medicine
    where medicine_id = p_medicine_id;
    
    start transaction;
    if v_stock >= p_stock then
		update medicine
        set stock = stock - p_stock
		where medicine_id = p_medicine_id;
        
        update patients
        set debt = debt + (p_stock * v_price)
        where patient_id = p_patient_id;
        
        commit;
        set p_message = 'Đã cấp phát thành công';
	else
		rollback;
        set p_message = 'ỗi: Số lượng tồn kho không đủ';
	end if;
end $$
delimiter ; 

call process_medicine(1, 1, 5, @msg);
select @msg;


-- lỗi
call process_medicine(1, 2, 10, @msg);
select @msg;

select * from patients;
select * from medicine;
