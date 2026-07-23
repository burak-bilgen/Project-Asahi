extends Node

## Domain events shared between otherwise independent systems.
@warning_ignore("unused_signal")
signal money_changed(new_amount: int, delta: int)
@warning_ignore("unused_signal")
signal day_started(day: int)
@warning_ignore("unused_signal")
signal job_accepted(job_id: StringName)
@warning_ignore("unused_signal")
signal job_completed(job_id: StringName)
@warning_ignore("unused_signal")
signal job_cancelled(job_id: StringName)
@warning_ignore("unused_signal")
signal job_board_opened
@warning_ignore("unused_signal")
signal upgrade_shop_opened
@warning_ignore("unused_signal")
signal upgrade_purchased(upgrade_id: StringName)
