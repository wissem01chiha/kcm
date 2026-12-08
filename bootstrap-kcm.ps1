# SPDX-License-Identifier: Apache-2.0
#
# SPDX-FileCopyrightText: 2026 wissem chiha

# https://stackoverflow.com/a/36954394
$p = &{python -V} 2>&1
# check if an ErrorRecord was returned
$version = if($p -is [System.Management.Automation.ErrorRecord])
{
    # grab the version string from the error message
    $p.Exception.Message
}
else 
{
    # otherwise return as is
    $p
}

# check if venv module is installed
python -m venv --help

python -m venv venv
.venv\Scripts\activate

pip install -r requirements.txt

