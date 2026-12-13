# AQUAWATCH RWANDA
## PHASE VI REPORT: ADVANCED PROGRAMMING AND AUDITING

**Student:** Michel Girinshuti  
**Student ID:** 29055  
**Group:** Wednesday (WED)  
**Course:** INSY 8311 — Database Development with PL/SQL  
**Instructor:** Eric Maniraguha  
**Academic Year:** 2026–2027, Semester I  
**Database:** Oracle AI Database 26ai  
**PDB:** `WED_29055_MICHEL_AQUAWATCH_DB`  
**Schema:** `MICHEL_ADMIN`

---

## 1. Introduction and Implementation Summary

Phase VI of the AquaWatch Rwanda project focuses on advanced PL/SQL programming, database auditing, access control, SQL performance analysis, and protection against SQL injection.

The objective was to introduce a date-based restriction on data modification operations while maintaining an audit trail of every attempted operation. The implementation extends the existing 16-table AquaWatch Rwanda database without replacing its existing Phase IV auditing structure.

The new implementation introduces the following components:

- A `HOLIDAYS` table for storing public holiday dates.
- A `DML_ATTEMPT_AUDIT` table for recording the outcomes of attempted data modification operations.
- A PL/SQL function for determining whether a date is a weekday or a registered public holiday.
- Simple triggers and a compound trigger to enforce the DML restriction.
- An autonomous transaction procedure to preserve audit records even when the original DML statement is rejected.
- Database roles for enforcing least-privilege access.
- SQL injection protection through bind variables.
- SQL Trace and TKPROF for analysing database performance.

The restriction applies to the following five operational tables:

1. `WATER_POINTS`
2. `FAULT_REPORTS`
3. `INSPECTIONS`
4. `WORK_ORDERS`
5. `MAINTENANCE_RECORDS`

Employees are prevented from performing INSERT, UPDATE, and DELETE operations on these tables from Monday to Friday and on dates registered in the `HOLIDAYS` table. Saturdays and Sundays are permitted unless the date is registered as a public holiday.

The existing `AUDIT_LOG` table remains responsible for recording changes to business records. The new `DML_ATTEMPT_AUDIT` table has a different responsibility: recording whether a DML attempt passed or failed the date-based policy.

## 2. Holiday Management and Upcoming-Month Calculation

The `HOLIDAYS` table stores public holiday dates as Oracle DATE values. A unique constraint on the holiday date prevents the same date from being registered more than once.

The administrator is responsible for entering the official public holidays for the upcoming month in advance. This allows the system to identify restricted dates before employees attempt to modify operational records.

The upcoming month is calculated dynamically using Oracle date functions.

The beginning of the upcoming month is calculated using:

```sql
ADD_MONTHS(TRUNC(SYSDATE, 'MM'), 1)
```

The beginning of the following month is calculated using:

```sql
ADD_MONTHS(TRUNC(SYSDATE, 'MM'), 2)
```

These expressions define a half-open date range. The first expression identifies the beginning of the upcoming month, while the second identifies the beginning of the month after it.

The system therefore includes dates greater than or equal to the first boundary and strictly less than the second boundary.

This approach has two important advantages:

- It automatically adjusts to different month lengths.
- It handles the transition from December to January without requiring manually specified month or year values.

For the actual holiday check, the implementation considers the entire calendar day rather than relying on an exact date-and-time match. This is important because Oracle DATE values can contain a time component. Checking from midnight up to, but not including, the following midnight prevents a holiday from being missed because of a stored time value.

The weekday calculation uses English three-letter day names, making the result independent of the database session's language settings.

**Result:** The holiday-management design supports advance registration of public holidays and dynamic calculation of the upcoming calendar month, including year-end transitions.

## 3. Trigger Implementation and the Compound Trigger

The date-based DML restriction is enforced through database triggers. This ensures that the policy is applied at database level rather than depending entirely on application-level validation.

Four operational tables use simple statement-level triggers:

- `FAULT_REPORTS`
- `INSPECTIONS`
- `WORK_ORDERS`
- `MAINTENANCE_RECORDS`

The `WATER_POINTS` table uses a compound trigger.

### 3.1 Simple Triggers

The simple triggers perform the following tasks:

1. Identify the DML operation being attempted.
2. Check the current date against the weekday and holiday policy.
3. Record the policy decision in the audit table.
4. Reject the operation if the date is restricted.
5. Display a clear application error message when an operation is denied.

When a restricted operation is attempted, the trigger records the denial before raising application error `-20061`.

This makes the restriction effective even when the operation originates from a database session rather than through the application's user interface.

### 3.2 Compound Trigger

The `WATER_POINTS` table uses a compound trigger to demonstrate multiple trigger timing sections within a single trigger definition.

The compound trigger contains the following sections:

- **BEFORE STATEMENT:** Checks the date policy and records the policy decision.
- **AFTER EACH ROW:** Increments a shared row counter for each affected row.
- **AFTER STATEMENT:** Reports the total number of rows processed by the statement.

The shared variables allow information to be maintained across the different timing sections during the execution of one DML statement.

### 3.3 Why a Compound Trigger Was Used

A compound trigger is useful when multiple stages of a DML operation need to share information.

Although simple triggers can enforce the date restriction, separate simple triggers do not share per-statement variables across their timing points. Implementing the same shared row-counting and statement-level behaviour with separate triggers would require additional logic and more complicated state management.

The compound trigger therefore provides a more cohesive implementation for `WATER_POINTS`.

It is important to clarify that compound triggers are not the only way to enforce this business rule. The simple triggers used on the other four tables are also capable of enforcing the restriction. The compound trigger was selected to demonstrate advanced trigger functionality and shared statement-level state.

**Result:** The trigger architecture applies the date policy to all five selected operational tables and demonstrates both simple and compound trigger programming.

## 4. Auditing Allowed and Denied DML Attempts

A major requirement of Phase VI was to record every attempted INSERT, UPDATE, and DELETE operation, including operations rejected by the database.

The implementation introduces the `DML_ATTEMPT_AUDIT` table and the `PKG_AQUAWATCH_PHASE6` package.

The audit information includes:

- Database session username.
- Date and time of the attempt.
- Target table.
- DML operation.
- Policy result (`ALLOWED` or `DENIED`).
- Session identifier.
- Optional client identifier.
- A message describing the policy decision or denial.

The database username is obtained through:

```sql
SYS_CONTEXT('USERENV', 'SESSION_USER')
```

This records the database account associated with the session rather than relying on an arbitrary value supplied by an application.

### 4.1 Autonomous Transactions

The audit procedure uses:

```sql
PRAGMA AUTONOMOUS_TRANSACTION;
```

An autonomous transaction operates independently of the transaction that invoked it.

This is particularly important when a trigger rejects an operation. Normally, when the original DML statement fails, its associated transaction work can be rolled back. If the audit insert were part of that same transaction, the record of the denied attempt could also disappear.

By using an autonomous transaction, the audit procedure commits the audit record independently.

The trigger can therefore:

1. Record the attempted operation as `DENIED`.
2. Commit the audit record through the autonomous transaction.
3. Raise application error `-20061`.
4. Cancel the original business DML operation.

The denied attempt remains visible in `DML_ATTEMPT_AUDIT` even though the original data modification is rejected.

### 4.2 Meaning of ALLOWED

An `ALLOWED` result means that the operation passed the date-based policy check.

It does not guarantee that the operation will ultimately succeed. Other database constraints, validation rules, or errors may still prevent the DML statement from completing. Similarly, an application may later roll back its outer transaction.

This distinction is important because the audit table records the policy decision, not the final committed state of the business transaction.

**Result:** The autonomous auditing mechanism preserves records of denied attempts and records allowed policy decisions independently of the original DML transaction.

## 5. SQL Trace and TKPROF Performance Analysis

SQL Trace and TKPROF were used to examine the performance characteristics of two different database workloads.

The first transaction involved a read/reporting query. The second involved an operational DML transaction against the AquaWatch database.

The tracing process involved enabling SQL Trace, executing the selected workload, disabling tracing, locating the generated trace files, and formatting them using TKPROF.

SQL Trace was configured to capture wait information and bind information where applicable.

### 5.1 Transaction 1: Read/Reporting Query

The first transaction focused on retrieving and analysing database information.

The purpose was to observe the database work associated with a read-oriented operation, including SQL parsing, execution, fetching, logical reads, and physical disk reads.

A reporting query may involve multiple fetch operations because Oracle can return the requested rows in batches. The number of fetches and the number of rows processed therefore help explain the cost of retrieving the result set.

### 5.2 Transaction 2: Operational DML

The second transaction focused on modifying operational data.

Unlike the reporting transaction, this workload also involved the Phase VI trigger and auditing mechanisms.

The database had to evaluate the date policy, execute the relevant trigger logic, and record the policy decision. This provides an opportunity to examine the additional database work introduced by auditing and trigger enforcement.

### 5.3 Performance Comparison

The two TKPROF reports were used to compare the following measurements:

| Measurement | Transaction 1: Read/report query | Transaction 2: Operational DML |
|---|---|---|
| Parse count | Recorded in TKPROF report 1 | Recorded in TKPROF report 2 |
| Execute count | Recorded in TKPROF report 1 | Recorded in TKPROF report 2 |
| Fetch count | Recorded in TKPROF report 1 | Recorded in TKPROF report 2 |
| Parse CPU and elapsed time | Recorded in TKPROF report 1 | Recorded in TKPROF report 2 |
| Execute CPU and elapsed time | Recorded in TKPROF report 1 | Recorded in TKPROF report 2 |
| Fetch CPU and elapsed time | Recorded in TKPROF report 1 | Recorded in TKPROF report 2 |
| Disk reads | Recorded in TKPROF report 1 | Recorded in TKPROF report 2 |
| Buffer gets | Recorded in TKPROF report 1 | Recorded in TKPROF report 2 |

### 5.4 Interpretation of the Results

The two workloads represent different types of database activity.

The read/reporting transaction is primarily concerned with retrieving records. Its performance is therefore evaluated by considering the execution cost of the query, the number of rows fetched, and the logical and physical I/O required to retrieve the results.

The operational DML transaction performs data modification and invokes additional database logic. Its execution cost includes the relevant trigger processing and the autonomous audit operation.

Parse, execute, and fetch counts provide different information:

- **Parse count:** Indicates how frequently Oracle had to parse SQL statements.
- **Execute count:** Indicates how frequently SQL statements were executed.
- **Fetch count:** Indicates how frequently Oracle fetched rows from query results.
- **CPU time:** Indicates the processor time consumed by the database operation.
- **Elapsed time:** Indicates the total time taken, including time spent waiting.
- **Disk reads:** Indicate physical reads from storage.
- **Buffer gets:** Indicate logical reads from the database buffer cache.

A high elapsed time does not automatically mean that a query is poorly written. It must be considered alongside CPU time, wait events, logical reads, physical reads, and the amount of data processed.

### 5.5 Possible Performance Improvements

Based on the performance information available through SQL Trace and TKPROF, the following improvements are appropriate areas for consideration:

1. Use bind variables to reduce unnecessary hard parsing and improve statement reuse.
2. Review execution plans before changing indexes or rewriting queries.
3. Optimise joins and filtering conditions when buffer gets or execution plans indicate unnecessary work.
4. Avoid creating unnecessary indexes because additional indexes increase the cost of INSERT, UPDATE, and DELETE operations.
5. Keep trigger logic focused on the required policy checks and auditing operations.
6. Monitor the additional overhead introduced by autonomous audit transactions.

**Result:** Two different database workloads were traced and formatted for performance analysis. Their TKPROF reports provide the detailed measurements needed to evaluate parsing, execution, fetching, and I/O behaviour.

## 6. Database Security and Access Control

Phase VI also introduces a least-privilege security approach.

The objective is to ensure that database users receive only the permissions required to perform their responsibilities.

Four database roles were introduced.

### 6.1 Employee Role

`AQUAWATCH_EMPLOYEE_ROLE`

This role provides employees with the required SELECT, INSERT, UPDATE, and DELETE privileges on the five operational tables.

Although employees have the necessary DML privileges, the database triggers continue to enforce the date-based restriction.

This separates permission to attempt an operation from permission to perform it under the business rules.

### 6.2 Auditor Role

`AQUAWATCH_AUDITOR_ROLE`

This role provides read-only access to:

- `DML_ATTEMPT_AUDIT`
- `HOLIDAYS`

Auditors can inspect the recorded policy decisions and holiday calendar without being allowed to modify those records.

### 6.3 Holiday Administrator Role

`AQUAWATCH_HOLIDAY_ADMIN_ROLE`

This role provides SELECT, INSERT, UPDATE, and DELETE privileges on the `HOLIDAYS` table.

The purpose is to allow authorised administrators to maintain the public holiday calendar without giving ordinary employees permission to change it.

### 6.4 Read-Only Role

`AQUAWATCH_READONLY_ROLE`

This role provides SELECT privileges on the operational tables but does not provide INSERT, UPDATE, or DELETE permissions.

A user assigned only this role cannot modify operational records.

### 6.5 Enforcement of the Security Model

The security design follows the principle of least privilege.

Ordinary employees must not own the protected tables or receive powerful system privileges such as DBA, `ALTER ANY TABLE`, or `CREATE ANY TRIGGER`.

They must also not receive direct INSERT, UPDATE, or DELETE privileges on the audit table or permission to modify the holiday calendar.

The test-date control package is restricted to the administrator and is not granted to ordinary employee roles.

A read-only user's attempt to execute an INSERT is rejected by Oracle's privilege system before the table trigger can run. This demonstrates that database privileges and trigger-based business rules provide different layers of protection.

**Result:** The role-based access-control design separates employee operations, auditing, holiday administration, and read-only access while preserving the date-based policy.

## 7. SQL Injection Protection

SQL injection is a security vulnerability that occurs when an application combines untrusted user input with SQL statements through unsafe string concatenation.

If user input is interpreted as part of the SQL command rather than as ordinary data, an attacker may be able to change the intended meaning of the query.

For example, a harmless demonstration payload such as:

```sql
' OR '1'='1
```

can be used to test whether an application incorrectly interprets user input as SQL syntax.

### 7.1 Prevention Through Bind Variables

The implementation demonstrates the use of bind variables.

A bind variable separates the SQL statement from the values supplied to it. Oracle therefore treats the supplied payload as a value rather than executing it as part of the SQL command.

For example:

```sql
VARIABLE username VARCHAR2(100);

EXEC :username := ''' OR ''1''=''1';

SELECT username
FROM app_users
WHERE username = :username;
```

The payload is treated as a literal username. It does not change the structure of the SQL statement or automatically bypass the WHERE condition.

### 7.2 Additional Security Measures

The following practices help prevent SQL injection and reduce database security risks:

- Use bind variables for user-supplied values.
- Avoid concatenating untrusted input into dynamic SQL.
- Validate and constrain application inputs.
- Give database application accounts only the privileges they require.
- Avoid exposing unnecessary database error details to application users.
- Use controlled procedures and packages for database operations where appropriate.

**Result:** The SQL injection demonstration uses a harmless test payload as a bind value, illustrating how parameterised SQL prevents user input from being interpreted as executable SQL syntax.

## 8. Testing Weekend and Holiday Behaviour on a Normal Weekday

The Phase VI policy depends on the date being evaluated. Testing only the actual current date would not be sufficient to demonstrate every required scenario.

The implementation therefore includes an administrator-controlled test-date override through the trusted application context and `PKG_AQUAWATCH_TEST_CONTROL`.

This mechanism allows the administrator to simulate a different date for controlled testing without changing the computer's system date or the Oracle database server's actual date.

The override is restricted to the administrator and is not available to ordinary employee roles.

The tests cover the following scenarios:

### 8.1 Weekday Restriction

A simulated weekday was used to test INSERT, UPDATE, and DELETE operations.

All three operations were rejected by the trigger, and the corresponding attempts were recorded as `DENIED` in the audit table.

### 8.2 Weekend Permission

A simulated Saturday was used to test an INSERT operation.

Because Saturday is not normally restricted by the policy, and the simulated date was not registered as a public holiday, the operation passed the date-policy check.

The audit table recorded the policy result as `ALLOWED`.

### 8.3 Public Holiday Restriction

A date registered in the `HOLIDAYS` table was used to test the holiday restriction.

The operation was rejected even though the simulated date was a weekend.

This confirms that the public holiday rule takes precedence over the normal weekend permission.

### 8.4 Restoring the Actual Date

After testing, the simulated date override was cleared.

The session therefore returned to using the actual database date for subsequent policy checks.

**Result:** The date-control tests demonstrated weekday denial, weekend permission, public holiday denial, and restoration of the normal date evaluation.

## 9. Test Results

The Phase VI tests were completed successfully.

The following table summarises the required scenarios and their outcomes.

| Required test | Result | Explanation |
|---|---|---|
| INSERT on a weekday | PASS | The trigger rejected the operation. |
| UPDATE on a weekday | PASS | The trigger rejected the operation. |
| DELETE on a weekday | PASS | The trigger rejected the operation. |
| INSERT on a permitted weekend | PASS | The operation passed the date-policy check. |
| INSERT on a public holiday | PASS | The trigger rejected the operation. |
| Audit record for allowed attempts | PASS | The policy decision was recorded. |
| Audit record for denied attempts | PASS | The autonomous audit transaction preserved the denial record. |
| Database username recorded | PASS | The session username was captured in the audit record. |
| Clear error message displayed | PASS | The denied operation raised application error `-20061`. |
| SQL Trace and TKPROF for two transactions | PASS | Both workloads were traced and formatted for analysis. |
| SQL injection payload treated as data | PASS | The bind-variable demonstration prevented the payload from changing SQL structure. |
| User without DML privileges blocked | PASS | Oracle rejected the operation because the user lacked the required privilege. |
| All five protected tables covered | PASS | The trigger design covers the five selected operational tables. |
| INSERT, UPDATE, and DELETE policy enforcement | PASS | The three operations are covered by the trigger implementation. |
| Test-date override cleared | PASS | The session returned to normal date evaluation. |

The test results demonstrate that the implementation meets the required functional and security objectives of Phase VI.

## 10. Personal Feedback

### 10.1 What Worked Well

The most successful part of this phase was the integration of PL/SQL triggers with autonomous transaction auditing.

The implementation demonstrated that database triggers can enforce business rules directly at the database level. This is important because it prevents users from bypassing the date restriction simply by accessing the database through a different application or SQL client.

The autonomous transaction approach was also particularly useful. It allowed the system to preserve records of denied operations even when the original DML statement was cancelled.

The use of a compound trigger on `WATER_POINTS` provided practical experience with multiple trigger timing sections and shared variables.

The role-based access-control structure also helped demonstrate how different database users can be assigned different responsibilities while following the principle of least privilege.

Finally, SQL Trace and TKPROF provided a way to examine database performance beyond simply checking whether SQL statements execute successfully.

### 10.2 What Was Difficult

One of the more challenging aspects was understanding how trigger execution interacts with transaction management.

In particular, recording a denied operation required more than simply inserting a row into an audit table. The audit record needed to survive the failure of the original DML statement. This required understanding autonomous transactions and why they are useful in auditing.

Another challenge was working with compound triggers and understanding how their timing sections share information during statement execution.

The date-based restriction also required careful handling of calendar dates, time components, public holidays, and the transition between months and years.

SQL Trace and TKPROF introduced another important learning experience because performance analysis requires interpreting several measurements together rather than relying on a single execution-time figure.

### 10.3 What I Would Improve

If I were to extend AquaWatch Rwanda further, I would introduce a more centralised business-policy configuration structure.

This would make it easier to manage additional restrictions without having to modify several trigger definitions.

I would also consider automating the import of official public holiday dates so that administrators would not have to maintain the calendar entirely through manual database operations.

Another improvement would be to integrate the database auditing mechanism with a more complete application-level identity system. This would allow the database audit trail to distinguish individual application users while continuing to preserve the trusted database session identity.

Finally, I would introduce automated regression tests for all protected tables and DML operations. This would make it easier to verify that future changes do not accidentally weaken the date restriction or auditing functionality.

## 11. Conclusion

Phase VI successfully extends the AquaWatch Rwanda database with advanced PL/SQL programming, date-based DML restrictions, public holiday management, auditing, access control, SQL injection protection, and performance analysis.

The implementation demonstrates how database triggers can enforce business rules independently of the application interface. It also demonstrates how autonomous transactions can preserve audit records when an attempted operation is rejected.

The combination of simple triggers and a compound trigger provides practical experience with different trigger structures, while the role-based security model separates the responsibilities of employees, auditors, holiday administrators, and read-only users.

The use of SQL Trace and TKPROF introduces a structured approach to evaluating database workloads and identifying opportunities for performance improvement.

Overall, this phase strengthened my understanding of advanced PL/SQL programming, database transaction management, auditing, security, and performance monitoring. It also demonstrated how these concepts can be applied to a practical database system designed to support rural water-point reliability and maintenance prioritisation in Rwanda.

**“Commit to the Lord whatever you do, and he will establish your plans.” — Proverbs 16:3**
