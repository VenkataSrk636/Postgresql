CREATE TRIGGER employee_email BEFORE INSERT OR UPDATE OF email ON hr.employees
FOR EACH ROW EXECUTE FUNCTION hr.normalize_email();
