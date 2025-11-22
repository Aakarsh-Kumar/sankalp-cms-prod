<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Batch;
use App\Models\BatchDayDate;
use App\Models\Lead;
use App\Models\Student;
use App\Models\Teacher;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class DashboardController extends Controller
{
    // function to show dashboard page
    public function index(Request $request)
    {
        $startDate = $request->start_date;
        $endDate = $request->end_date;

        // If start and end dates are provided, filter by date range
        $batchQuery = Batch::query();
        if ($startDate && $endDate) {
            $batchQuery->whereBetween('created_at', [$startDate, $endDate]);
        }
        $totalBatch = $batchQuery->count();

        $studentQuery = Student::query();
        if ($startDate && $endDate) {
            $studentQuery->whereBetween('created_at', [$startDate, $endDate]);
        }
        $totalStudent = $studentQuery->count();

        $leadQuery = Lead::query();
        if ($startDate && $endDate) {
            $leadQuery->whereBetween('created_at', [$startDate, $endDate]);
        }
        $totalLead = $leadQuery->count();

        return view('admin.dashboard', compact(
            'totalBatch',
            'totalStudent',
            'totalLead'
        ));
    }
}
