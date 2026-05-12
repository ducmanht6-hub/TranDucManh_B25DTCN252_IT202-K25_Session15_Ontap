drop database if exists ArmyManagement;

create database ArmyManagement;
use ArmyManagement;

create table units(
	unit_id int primary key not null,
    unit_name varchar(100) not null,
    location varchar(100) not null,
    commander_name varchar(100) not null
);

create table soldiers(
	soldier_id int primary key not null,
    full_name varchar(100) not null,
    rank_level varchar(100) not null,
    phone_number int unique not null,
    unit_id int,
    birth_date date not null,
    foreign key (unit_id) references units(unit_id)
);

create table missions(
	mission_id int primary key not null,
    mission_name varchar(100) not null,
    start_date date not null,
    budget int check (budget > 0),
    status varchar(100) not null
);

create table assignments(
	assignment_id int primary key not null,
    soldier_id int,
    mission_id int,
    role varchar(100) not null,
    assigned_date datetime default current_timestamp,
    foreign key (soldier_id) references soldiers(soldier_id),
    foreign key (mission_id) references missions(mission_id)
);

create table training_log(
	log_id int primary key not null,
    soldier_id int,
    activity_name varchar(100) not null,
	result_score decimal(4,2) check (result_score between 0.0 and 10.0) default 5.0,
    log_date date,
    foreign key (soldier_id) references soldiers(soldier_id)
);

insert into units values
(1, 'Sư đoàn Bộ binh 1', 'Hà Nội', 'Nguyễn Chí Thanh'),
(2, 'Lữ đoàn Đặc công 2', 'Nha Trang', 'Phạm Văn Trà'),
(3, 'Trung đoàn Pháo binh 3', 'Đà Nẵng', 'Trần Can'),
(4, 'Sư đoàn Không quân 4', 'Biên Hòa', 'Lê Trọng Tấn'),
(5, 'Bộ tư lệnh Vùng 5 Hải quân', 'Phú Quốc', 'Nguyễn Văn Hiến');

insert into soldiers values
(101, 'Nguyễn Văn Quyết', 'Thượng úy', 090111222, 1, '1995-05-15'),
(102, 'Trần Minh Chiến', 'Trung úy', 090333444, 1, '1998-11-20'),
(103, 'Lê Hồng Anh', 'Thiếu tá', 091555666, 2, '1985-02-10'),
(104, 'Phạm Đức Thắng', 'Thượng úy', 098777888, 3, '2001-07-25'),
(105, 'Hoàng Phi Hổ', 'Binh nhất', 097999000, 5, '2003-12-30');

insert into missions values
(501, 'Chiến dịch Xanh', '2024-01-01', 600000000, 'Ongoing'),
(502, 'Cứu hộ bão lũ', '2024-05-10', 200000000, 'Completed'),
(503, 'Chiến dịch Biên giới', '2024-06-15', 1500000000, 'Planned'),
(504, 'Diễn tập thực địa', '2024-03-20', 450000000, 'Completed'),
(505, 'Tuần tra biển đảo', '2024-02-15', 800000000, 'Ongoing');

insert into assignments values
(1, 101, 501, 'Chỉ huy mũi nhọn', '2024-01-01'),
(2, 102, 501, 'Trinh sát', '2024-01-01'),
(3, 103, 502, 'Đội trưởng cứu hộ', '2024-05-10'),
(4, 104, 504, 'Pháo thủ', '2024-03-20'),
(5, 105, 505, 'Tuần tra viên', '2024-02-15');

insert into training_log values
(1, 101, 'Bắn súng AK47', 9.5, '2024-01-10'),
(2, 102, 'Chạy vũ trang 10km', 4.5, '2023-12-15'),
(3, 103, 'Chiến thuật đặc công', 8.0, '2024-02-20'),
(4, 104, 'Kỹ thuật pháo binh', 2.5, '2023-11-05'),
(5, 105, 'Bơi sinh tồn', 7.0, '2024-03-01');
-- câu 1 
update missions set budget = budget * 1.15
where status = 'Ongoing' and budget < 500000000;
-- câu 2 
delete from training_log
where result_score < 3.0 and log_date < '2024-01-10';
-- câu 3 
select full_name, rank_level, unit_id from soldiers
where rank_level = 'Thượng úy' or unit_id = 1;
-- câu 4
select * from missions
where budget between 100000000 and 5000000000 and mission_name like '%Chiến dịch%';
-- câu 5
select * from soldiers
order by birth_date asc
limit 3 offset 3;
-- câu 6
select s.full_name, u.unit_name, m.mission_name, a.role from soldiers s
join units u on s.unit_id = u.unit_id
join assignments a on a.soldier_id = s.soldier_id
join missions m on m.mission_id = a.mission_id;
-- câu 7 
select u.unit_name, sum(m.budget) as tong_ngan_sach, m.status from units u
join soldiers s on u.unit_id = s.unit_id
join assignments a on a.soldier_id = s.soldier_id
join missions m on m.mission_id = a.mission_id
where m.status = 'Completed'
group by u.unit_name
having sum(m.budget) > 1000000000;
-- câu 8
select * from training_log order by result_score desc
limit 1;
-- câu 9
create index idx_soldiers on soldiers(full_name, rank_level);
-- câu 10
create or replace view v_units as
select u.unit_name, count(*) as tong_so_quan, count(*) as tong_nhiem_vu from units u
join soldiers s on u.unit_id = s.unit_id
join assignments a on  s.soldier_id = a.soldier_id
group by u.unit_name;

select * from v_units;
-- câu 11
delimiter //
create trigger tg_completed
after update on missions
for each row
begin
	    if new.status = 'Completed' then
        insert into training_log (soldier_id, log_date, result_score, notes)
        select a.soldier_id, curdate(), 0, 'Mission Accomplished'
        from ASSIGNMENTS a
        where a.mission_id = new.`mission_id`;
    end if;
end //
delimiter ;

-- câu 12
delimiter //
create trigger tg_add_soldier
before insert on soldiers
for each row
begin
	if new.rank_level = '' then
		set new.rank_level = 'Binh Nhì';
	end if;
end //
delimiter ;

call tg_add_soldier;

-- câu 13
delimiter //
create procedure sp_soldiers(
	in p_soldier_id int,
    out p_message varchar(20)
)
begin
	declare quysegg decimal(4,2);
    select result_score into quysegg from training_log
    where soldier_id = p_soldier_id;
    
	if quysegg > 8.0 then
		set p_message = 'Excellent';
	elseif quysegg > 5.0 then
		set p_message = 'Good';
	elseif quysegg < 5.0 then
		set p_message = 'Need Training';
	end if;
end //
delimiter ;

set @abc = '';
call sp_soldiers(2, @abc);
