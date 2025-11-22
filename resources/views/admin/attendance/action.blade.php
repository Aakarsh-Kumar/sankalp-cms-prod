<div class="btn-group">
    <a href="{{ route('admin.attendance.show', $row->id) }}" class="btn btn-sm btn-info">
        <i class="bi bi-eye"></i>
    </a>
    @can('create_attendance')
        <a href="{{ route('admin.attendance.edit', $row->id) }}" class="btn btn-sm btn-primary">
            <i class="bi bi-pencil"></i>
        </a>
    @endcan
</div>
