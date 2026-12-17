unit SrvAccessDef;

{$I COND_DEF.INC}

interface

const
  (* Return values of GetArchiveRelatedRight/ GetProjectRelatedRight *)
                   // -1 = unknown user/ transaction ID
  LevelNone   = 0; // 0: Guest account
  LevelRO     = 1; // 1 - 3: these levels may be granted by default or related
  LevelRW     = 2; //        to single projects.
  LevelPAdmin = 3; //
  LevelAAdmin = 4; // 4: level cannot be granted related to single projects.
                   //    Archive administrators keep your rights.

  (* You should not change the strings below!
     The client searches for the substring 'Granted level: None' when parsing
     the server's error message! Changing this string may lead to immediate
     client log out after any access fault. *)

  (* Unauthorized client request - message transmitted to client *)
  (* operation needs a higher access level *)
  Levels = 'You don''t have the required access right for this operation.' +
            #10#13 + 'Requested level: %s / Granted level: %s';

  (* server cannot find a valid account *)
  Unknown = 'Server reports an unknown or expired user account.';

  (* invalid client version *)
  InvClient = 'Server exception in object [%s]:' + #10#13 +
              'You are probably using an outdated client version.' + #10#13 +
              'This server requires at least client version %d.%2.2d.' + #10#13 +
              'Please contact your archive administrator.';

  (* invalid client timestamp *)
  InvClientTime = 'Server exception in object [%s]:' + #10#13 +
                  'You local time is outside of the required range.' + #10#13 +
                  '(+/- 2h Servertime max).' + #10#13 +
                  'Please contact your archive administrator.';

  (* Unauthorized client request - server log file message *)
  AccessFault = ' !! Access denied (403): %s - ID: %d - %s';

var
  AccLevel : Array[0..4] of String = ('Guest.',
                                      'Read-Only.',
                                      'Read-Write.',
                                      'Project Administrator.',
                                      'Archive Administrator.');

implementation
end.
