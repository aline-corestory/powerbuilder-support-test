$PBExportHeader$nvo_database.sru
forward
global type nvo_database from nonvisualobject
end type
end forward

global type nvo_database from nonvisualobject
end type
global nvo_database nvo_database

type variables
  private string is_server
  private string is_database
  private string is_userid
  private string is_password
  private boolean ib_connected = false
  private transaction itr_connection
end variables

forward prototypes
public function integer of_connect ()
public function integer of_disconnect ()
public function boolean of_is_connected ()
public function integer of_execute_sql (string as_sql)
public function long of_get_next_id (string as_table_name)
public subroutine of_set_credentials (string as_server, string as_database, string as_userid, string as_password)
end prototypes

public subroutine of_set_credentials (string as_server, string as_database, string as_userid, string as_password);
  is_server = as_server
  is_database = as_database
  is_userid = as_userid
  is_password = as_password
end subroutine

public function integer of_connect ();
  IF ib_connected THEN RETURN 1

  itr_connection = CREATE transaction

  itr_connection.DBMS = "SNC SQL Native Client(OLE DB)"
  itr_connection.ServerName = is_server
  itr_connection.Database = is_database
  itr_connection.LogID = is_userid
  itr_connection.LogPass = is_password
  itr_connection.AutoCommit = false

  CONNECT USING itr_connection;

  IF itr_connection.SQLCode = 0 THEN
    ib_connected = true
    RETURN 1
  ELSE
    DESTROY itr_connection
    RETURN -1
  END IF
end function

public function integer of_disconnect ();
  IF NOT ib_connected THEN RETURN 1

  DISCONNECT USING itr_connection;
  DESTROY itr_connection
  ib_connected = false

  RETURN 1
end function

public function boolean of_is_connected ();
  RETURN ib_connected
end function

public function integer of_execute_sql (string as_sql);
  IF NOT ib_connected THEN RETURN -1

  EXECUTE IMMEDIATE :as_sql USING itr_connection;

  IF itr_connection.SQLCode = 0 THEN
    COMMIT USING itr_connection;
    RETURN 1
  ELSE
    ROLLBACK USING itr_connection;
    RETURN -1
  END IF
end function

public function long of_get_next_id (string as_table_name);
  // Get the next available ID for a given table
  long ll_next_id

  IF NOT ib_connected THEN RETURN -1

  SELECT MAX(id) + 1
    INTO :ll_next_id
    FROM id_sequence
    WHERE table_name = :as_table_name
    USING itr_connection;

  IF itr_connection.SQLCode <> 0 THEN
    ll_next_id = 1
  END IF

  IF IsNull(ll_next_id) THEN ll_next_id = 1

  // Update the sequence table
  UPDATE id_sequence
    SET id = :ll_next_id
    WHERE table_name = :as_table_name
    USING itr_connection;

  IF itr_connection.SQLCode <> 0 THEN
    INSERT INTO id_sequence (table_name, id)
      VALUES (:as_table_name, :ll_next_id)
      USING itr_connection;
  END IF

  COMMIT USING itr_connection;

  RETURN ll_next_id
end function

on nvo_database.create
  call super::create
  TriggerEvent(this, "constructor")
end on

on nvo_database.destroy
  TriggerEvent(this, "destructor")
  of_disconnect()
  call super::destroy
end on
