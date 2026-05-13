use social_network_pro;

create index idx_post_create_At
on posts(created_at);


INSERT INTO users(username, full_name, gender, email, password, birthdate, hometown)
VALUES
('an', 'Nguyen Van An', 'Nam', 'an@gmail.com', '123', '1990-01-01', 'Ha Noi'),
('binh', 'Tran Thi Binh', 'Nu', 'binh@gmail.com', '123', '1992-02-15', 'TP.HCM'),
('chi', 'Le Minh Chi', 'Nu', 'chi@gmail.com', '123', '1991-03-10', 'Da Nang');

INSERT INTO posts(user_id, content)
VALUES
(1, 'Hello everyone'),
(2, 'Learning MySQL'),
(3, 'Today is a beautiful day');

INSERT INTO likes(post_id, user_id)
VALUES
(1,2),
(1,3),
(2,1);

INSERT INTO comments(post_id, user_id, content)
VALUES
(1,2,'Nice post'),
(1,3,'Great'),
(2,1,'Good luck');

INSERT INTO friends(user_id, friend_id, status)
VALUES
(1,2,'accepted'),
(1,3,'accepted'),
(2,3,'pending');

create or replace view view_user_info as
select user_id, username, email, created_at from users;
select * from view_user_info;

create or replace view  view_post_statistics as select   p.post_id,p.content, u.username, count(distinct l.user_id) as so_luot_thich, 
count(distinct c.comment_id)as  so_luot_binh_luan 
from   posts p left join users u on p.user_id=u.user_id 
left join   likes l on    p.post_id=l.post_id  
left join   comments c  on p.post_id=c.post_id  
group by  p.post_id,p.content, u.username;

select * from view_post_statistics;


delimiter //
create procedure sp_add_user(in p_username varchar(50), in p_full_name varchar(20),  in p_password varchar(50), in p_email varchar(50) )
begin 

Declare email_count int default 0 ;
select count(*) into  email_count from users where binary  p_email=binary email;

if email_count >0 then 
select "email da ton tai " as message ;
else 


insert into users (username,full_name,password,email) values 
(p_username,p_full_name, p_password, p_email);

end if ;

end //
delimiter ; 

drop procedure sp_add_user;

call sp_add_user("lac" ,"lac", "laccc", "thanh@gmail.com");
select * from users ;


delimiter //
create procedure sp_create_post(in p_user_id int,in p_content varchar(100), out p_new_post_id int)
begin 
    INSERT INTO posts(user_id, content)
    VALUES (p_user_id, p_content);
    
    set p_new_post_id = last_insert_id();
end //
delimiter ;

select *  from posts;


drop procedure sp_create_post;
call sp_create_post(26, "may con gaa deeee", @p_new_post_id);
select @p_new_post_id;

-- 5
delimiter //
create procedure sp_get_friends(in p_user_id int, in p_limit int , in p_offset int )
begin

    SELECT 
        u.user_id,
        u.username,
        u.full_name,
        u.email,
        f.created_at
    FROM friends f
    JOIN users u 
        ON f.friend_id = u.user_id
    WHERE f.user_id = p_user_id
          AND f.status = 'accepted'
    LIMIT p_limit
    OFFSET p_offset;

end //
delimiter ;

drop procedure sp_get_friends;

call sp_get_friends(4, 4, 1);
select * from friends;


