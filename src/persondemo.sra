$PBExportHeader$persondemo.sra
forward
global type persondemo from application
end type
end forward

global type persondemo from application
string appname = "PersonDemo"
string displayname = "Person Management Demo"
end type

on persondemo.create
  appname = "persondemo"
  message = create message
  sqlca = create transaction
  sqlda = create dynamicdescriptionarea
  sqlsa = create dynamicstagingarea
  error = create error
end on

on persondemo.destroy
  destroy(message)
  destroy(sqlca)
  destroy(sqlda)
  destroy(sqlsa)
  destroy(error)
end on

event open;
  // Connect to database
  sqlca.DBMS = "ODBC"
  sqlca.AutoCommit = False
  sqlca.DBParm = ProfileString("persondemo.ini", "Database", "DBParm", "ConnectString='DSN=PersonDemoDB'")

  CONNECT USING sqlca;

  IF sqlca.SQLCode <> 0 THEN
    MessageBox("Database Error", "Failed to connect to database: " + sqlca.SQLErrText)
    HALT CLOSE
  END IF

  // Open the main window
  Open(w_main)
end event

event close;
  DISCONNECT USING sqlca;
end event

event systemerror;
  string ls_msg
  ls_msg = "System Error: " + String(error.number) + "~r~n"
  ls_msg += "Object: " + error.objectname + "~r~n"
  ls_msg += "Line: " + String(error.line) + "~r~n"
  ls_msg += error.text

  MessageBox("System Error", ls_msg, StopSign!)
end event
