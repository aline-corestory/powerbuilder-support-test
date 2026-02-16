$PBExportHeader$nvo_person_service.sru
forward
global type nvo_person_service from nonvisualobject
end type
end forward

global type nvo_person_service from nonvisualobject
end type
global nvo_person_service nvo_person_service

type variables
  private nvo_database inv_db
end variables

forward prototypes
public function long of_create_person (string as_first, string as_last, string as_email, date ad_dob)
public function integer of_update_person (long al_id, string as_first, string as_last, string as_email)
public function integer of_delete_person (long al_id)
public function integer of_search_persons (ref string as_results[], string as_criteria)
public function boolean of_email_exists (string as_email, long al_exclude_id)
public function string of_get_full_name (long al_id)
end prototypes

public function long of_create_person (string as_first, string as_last, string as_email, date ad_dob);
  long ll_id

  // Check for duplicate email
  IF of_email_exists(as_email, 0) THEN
    RETURN -2  // Duplicate email
  END IF

  ll_id = inv_db.of_get_next_id("person")
  IF ll_id < 0 THEN RETURN -1

  INSERT INTO person (person_id, first_name, last_name, email, date_of_birth, created_date, active_flag)
    VALUES (:ll_id, :as_first, :as_last, :as_email, :ad_dob, Today(), 'Y')
    USING sqlca;

  IF sqlca.SQLCode = 0 THEN
    COMMIT USING sqlca;
    RETURN ll_id
  ELSE
    ROLLBACK USING sqlca;
    RETURN -1
  END IF
end function

public function integer of_update_person (long al_id, string as_first, string as_last, string as_email);
  // Check for duplicate email excluding current person
  IF of_email_exists(as_email, al_id) THEN
    RETURN -2
  END IF

  UPDATE person
    SET first_name = :as_first,
        last_name = :as_last,
        email = :as_email,
        modified_date = Today()
    WHERE person_id = :al_id
    USING sqlca;

  IF sqlca.SQLCode = 0 THEN
    COMMIT USING sqlca;
    RETURN 1
  ELSE
    ROLLBACK USING sqlca;
    RETURN -1
  END IF
end function

public function integer of_delete_person (long al_id);
  // Soft delete - set active flag to N
  UPDATE person
    SET active_flag = 'N',
        modified_date = Today()
    WHERE person_id = :al_id
    USING sqlca;

  IF sqlca.SQLCode = 0 THEN
    COMMIT USING sqlca;
    RETURN 1
  ELSE
    ROLLBACK USING sqlca;
    RETURN -1
  END IF
end function

public function integer of_search_persons (ref string as_results[], string as_criteria);
  // Search persons by name or email
  long ll_id
  string ls_name, ls_email
  integer li_count
  string ls_search

  li_count = 0
  ls_search = "%" + Lower(as_criteria) + "%"

  DECLARE cur_search CURSOR FOR
    SELECT person_id, first_name + ' ' + last_name, email
      FROM person
      WHERE (Lower(first_name) LIKE :ls_search
         OR  Lower(last_name) LIKE :ls_search
         OR  Lower(email) LIKE :ls_search)
        AND active_flag = 'Y'
      ORDER BY last_name, first_name
    USING sqlca;

  OPEN cur_search;
  FETCH cur_search INTO :ll_id, :ls_name, :ls_email;

  DO WHILE sqlca.SQLCode = 0
    li_count ++
    as_results[li_count] = String(ll_id) + "|" + ls_name + "|" + ls_email
    FETCH cur_search INTO :ll_id, :ls_name, :ls_email;
  LOOP

  CLOSE cur_search;

  RETURN li_count
end function

public function boolean of_email_exists (string as_email, long al_exclude_id);
  long ll_count

  SELECT COUNT(*)
    INTO :ll_count
    FROM person
    WHERE Lower(email) = Lower(:as_email)
      AND person_id <> :al_exclude_id
      AND active_flag = 'Y'
    USING sqlca;

  RETURN (ll_count > 0)
end function

public function string of_get_full_name (long al_id);
  string ls_first, ls_last

  SELECT first_name, last_name
    INTO :ls_first, :ls_last
    FROM person
    WHERE person_id = :al_id
    USING sqlca;

  IF sqlca.SQLCode = 0 THEN
    RETURN Trim(ls_first) + " " + Trim(ls_last)
  ELSE
    RETURN ""
  END IF
end function

on nvo_person_service.create
  call super::create
  inv_db = CREATE nvo_database
end on

on nvo_person_service.destroy
  DESTROY inv_db
  call super::destroy
end on
