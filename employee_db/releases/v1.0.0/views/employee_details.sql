CREATE VIEW hr.employee_details AS
SELECT e.employee_id, e.employee_name, e.email, d.department_name
FROM hr.employees e JOIN hr.departments d USING (department_id);
