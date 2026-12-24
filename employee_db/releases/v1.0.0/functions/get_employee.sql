CREATE FUNCTION hr.get_employee(p_id bigint)
RETURNS SETOF hr.employees LANGUAGE sql STABLE AS $$
    SELECT * FROM hr.employees WHERE employee_id = p_id;
$$;
