# Optional PHP check

Skip this folder when installing PostgreSQL or copying the website. Keep it in the repository for development. The scripts do not run automatically.

To test on a machine with PHP 8.2 or newer, open a terminal at the roadsafe_v2 repository root and run

    php checks/enforcement.php

Expect a line starting with PASS. The script reads the two police controllers and the procedure definitions, compares eight action names, and uses simulated requests and storage to test both payload formats, officer identity, access checks, evidence IDs and the JSON restore guard.

It never contacts the real Hub or PostgreSQL. A pass cannot confirm live integration. If PHP is missing on the database VM, skip the check. No need to install PHP solely for this step.
