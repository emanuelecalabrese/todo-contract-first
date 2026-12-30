# Database testing scenarios

|  ID |                   CASE                   |   Type   |                              Expected Result                              |       Constraints                            |  Status     |
|:---:|:----------------------------------------:|:--------:|:-------------------------------------------------------------------------:|:--------------------------------------------:|:-----------:|
| T01 | Minimal valid task                       | positive | row created; status, version and timestamps from defaults; parent_id NULL |           —                                  |   ✅        |
| T02 | NULL title                               | negative | rejected                                                                  | tasks_title_not_null                         |   ✅        |
| T03 | Empty title                              | negative | rejected                                                                  | tasks_title_is_not_empty                     |   ✅        |
| T04 | Whitespaces in title                     | negative | rejected                                                                  | tasks_title_is_not_empty                     |   ✅        |
| T05 | status 'pizza'                           | negative | rejected                                                                  | tasks_status_is_valid                        |   ✅        |
| T06 | status 'TO DO'                           | negative | rejected                                                                  | tasks_status_is_valid                        |   ✅        |
| T07 | status 'DONE'                            | negative | rejected                                                                  | tasks_status_is_valid                        |   ✅        |
| T08 | status NULL                              | negative | rejected                                                                  | tasks_status_not_null                        |   ✅        |
| T09 | version = 0                              | negative | rejected                                                                  | tasks_version_is_positive                    |   ✅        |
| T10 | version = NULL                           | negative | rejected                                                                  | tasks_version_not_null                       |   ✅        |
| T11 | Non-existing parent_id                   | negative | rejected                                                                  | tasks_parent_id_fkey                         |             |
| T12 | Task set as its own parent(UPDATE)       | negative | rejected                                                                  | tasks_parent_is_not_self                     |             |
| T13 | Delete parent with a three-level subtree | positive | parent and all descendants deleted                                        | tasks_parent_id_fkey (ON DELETE CASCADE)     |             |
| T14 | Cycle A -> B -> A                        | negative | rejected                                                                  |            —                                 |             |
| T15 | Title with a single tab                  | negative | rejected                                                                  | tasks_title_is_not_empty                     |             |
