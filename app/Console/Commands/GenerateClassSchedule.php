<?php

namespace App\Console\Commands;

use App\Models\Batch;
use App\Models\BatchDayDate;
use Carbon\Carbon;
use Illuminate\Console\Command;

class GenerateClassSchedule extends Command
{
    /**
     * The name and signature of the console command.
     *
     * @var string
     */
    protected $signature = 'app:generate-class-schedule';

    /**
     * The console command description.
     *
     * @var string
     */
    protected $description = 'Command description';

    /**
     * Execute the console command.
     */
    public function handle()
    {
        $batches = Batch::with('batch_days')->whereIn('status', [1, 2])->get(); // Include both Running and Completed
        $today = Carbon::now();
        
        // Generate schedules for the past 4 weeks and current week up to today
        $startDate = $today->copy()->subWeeks(4);
        $endDate = $today->copy();
        
        // Day mapping: our system uses 1-7 where 1=Saturday, Carbon uses 0-6 where 0=Sunday
        $dayMapping = [
            1 => 6, // Saturday
            2 => 0, // Sunday  
            3 => 1, // Monday
            4 => 2, // Tuesday
            5 => 3, // Wednesday
            6 => 4, // Thursday
            7 => 5, // Friday
        ];
        
        foreach ($batches as $batch) {
            foreach ($batch->batch_days as $batchDay) {
                $targetCarbonDay = $dayMapping[$batchDay->day];
                
                // Start from the beginning of the date range
                $current = $startDate->copy();
                
                // Find all occurrences of the target day in the range
                while ($current <= $endDate) {
                    // Check if current day matches our target day
                    if ($current->dayOfWeek == $targetCarbonDay) {
                        $classDate = $current->copy();
                        
                        // Only create if doesn't exist and is not before batch creation date
                        if (!BatchDayDate::where('batch_day_id', $batchDay->id)
                            ->where('date', $classDate->format('Y-m-d'))
                            ->exists() 
                            && $classDate->gte($batch->created_at)) {
                            
                            BatchDayDate::create([
                                'batch_day_id' => $batchDay->id,
                                'date' => $classDate->format('Y-m-d'),
                                'day' => $batchDay->day
                            ]);
                        }
                    }
                    
                    $current->addDay();
                }
            }
        }

        $this->info('Class schedule generated successfully for past 4 weeks and current week up to today.');
    }
}
