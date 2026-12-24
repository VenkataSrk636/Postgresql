CREATE PROCEDURE hr.add_employee(p_name text, p_email text, p_department bigint)
LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO hr.employees (employee_name, email, department_id)
    VALUES (p_name, p_email, p_department);
END;
$$;
