create database EMERGENCY_CONTROL_PANEL_DESIGN;
use EMERGENCY_CONTROL_PANEL_DESIGN;

create table Patients(
    Patient_ID varchar(5) primary key,
    Full_Name varchar(100) not null,
    Admission_Time datetime default current_timestamp
);

create table Vitals_Logs (
    Log_ID int primary key auto_increment,
    Patient_ID varchar(5) not null,
    Heart_Rate int not null check (Heart_Rate > 0),
    Blood_Pressure varchar(10),
    Record_Time datetime default current_timestamp,
    foreign key (Patient_ID) references Patients(Patient_ID)
);

create index idx_patient_record_time
on Vitals_Logs (Patient_ID, Record_Time desc);

insert into Patients (Patient_ID, Full_Name)
values('BN001', 'Nguyen Van A'),
      ('BN002', 'Tran Thi B'),
      ('BN003', 'Le Van C');

insert into Vitals_Logs (Patient_ID, Heart_Rate, Blood_Pressure, Record_Time)
values('BN001', 80, '120/80', '2026-05-05 10:00:00'),
      ('BN001', 130, '140/90', '2026-05-05 10:05:00'),
      ('BN002', 45, '110/70', '2026-05-05 10:02:00');

create view ER_Dashboard_View as
select
    p.Patient_ID,
    p.Full_Name,
    coalesce(cast(v.Heart_Rate as char), 'PENDING') as Heart_Rate,
    v.Blood_Pressure,
    v.Record_Time,
    case
        when v.Heart_Rate > 120 or v.Heart_Rate < 50 then 'CRITICAL'
        when v.Heart_Rate is null then 'PENDING'
        else 'STABLE'
    end as Urgency_Level
from Patients p
left join Vitals_Logs v
on p.Patient_ID = v.Patient_ID
and v.Record_Time = (
    select max(v2.Record_Time)
    from Vitals_Logs v2
    where v2.Patient_ID = p.Patient_ID
);

select * from ER_Dashboard_View;

update ER_Dashboard_View
set Heart_Rate = 90
where Patient_ID = 'BN001';

insert into ER_Dashboard_View (Patient_ID, Full_Name)
values ('BN004', 'Test');