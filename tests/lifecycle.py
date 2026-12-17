"""Exercise the shipped CLI against disposable projects, including stale clients."""
import json
import subprocess
import tempfile
from pathlib import Path

binary = Path(__file__).resolve().parents[1] / 'build/glance-store'
with tempfile.TemporaryDirectory() as temp:
    folder = Path(temp)
    data = folder / 'payload.json'

    def call(*args, ok=True):
        result = subprocess.run([binary, '--store', folder, *map(str, args)],
                                text=True, capture_output=True)
        assert (result.returncode == 0) == ok, (args, result.stderr)
        return result.stdout if ok else result.stderr

    def projects():
        return json.loads(call('list'))['projects']

    def current():
        return projects()['demo']

    original = dict(goal='Goal', status='Open', checkpoint='First', name='Atlas',
                    next='Review', sources='Notes', checklist=[dict(id='a', title='Plan', done=False)])
    data.write_text(json.dumps(original))
    call('enroll', 'demo', 'request', 'agent', data)
    data.write_text(json.dumps(dict(goal='Goal', status='Ready', checkpoint='Second')))
    call('update', 'demo', 'agent', 1, data)
    expected = dict(original, status='Ready', checkpoint='Second')
    assert current()['status'] == expected, 'Update dropped omitted fields'
    def manage(action, *args, ok=True, token=None):
        record = current()
        rev = record.get('updateToken', record['version'])
        call('manage', 'demo', token or rev, action, *args, ok=ok)

    saved = current()['updatedAt']
    data.write_text(json.dumps({'name': 'Oceans', 'next': None}))
    manage('edit', data)
    changed = dict(expected, name='Oceans')
    del changed['next']
    assert current()['status'] == changed and current()['updatedAt'] == saved
    manage('edit', data, token=2, ok=False)
    for invalid in [{'goal': None}, {'next': 3}, {'name': ' '}, {'contextURL': 'bogus'}]:
        data.write_text(json.dumps(invalid))
        manage('edit', data, ok=False)
    manage('undo')
    assert current()['status'] == expected
    manage('undo')
    assert current()['status'] == original
    call('migrate')
    stale = current()['updateToken']
    manage('pin')
    assert current()['pinned'] is True
    manage('unpin')
    assert not current().get('pinned')
    manage('disconnect', 'agent')
    assert current()['sessions'] == [] and current()['formerSaver'] == 'agent'
    data.write_text(json.dumps(original))
    call('update', 'demo', 'agent', current()['updateToken'], data, ok=False)
    call('connect', 'demo', 'new')
    manage('delete', 'confirm-delete', ok=False)
    manage('archive')
    assert current()['archived'] == 'archived'
    call('connect', 'demo', 'other', ok=False)
    call('update', 'demo', 'new', current()['updateToken'], data, ok=False)
    manage('edit', data, ok=False)
    manage('restore', token=stale, ok=False)
    manage('restore')
    assert 'archived' not in current() and current()['status'] == original
    manage('complete')
    assert current()['archived'] == 'completed'
    manage('delete', ok=False)
    call('enroll', 'keep', 'other', 'new', data)
    manage('delete', 'confirm-delete')
    assert list(projects()) == ['keep'] and data.exists()
    assert "Choose a new project ID" in call('enroll', 'demo', 'again', 'new', data, ok=False)
    pending = dict(original, currentMilestoneID='a')
    data.write_text(json.dumps(pending))
    call('enroll', 'last', 'final', 'new', data)
    finished = dict(original, checklist=[dict(id='a', title='Plan', done=True)])
    data.write_text(json.dumps(finished))
    call('update', 'last', 'new', projects()['last']['updateToken'], data)
    assert projects()['last']['status'] == finished
    closed = dict(finished, checkpointClosure=dict(state='complete', finishCondition='Ready', evidence='Passed'),
                  health=dict(state='checkpoint-complete', reason='Checked'))
    data.write_text(json.dumps(closed))
    call('update', 'last', 'new', projects()['last']['updateToken'], data)
    data.write_text(json.dumps(dict(goal='Goal', status='Started', checkpoint='Different')))
    call('update', 'last', 'new', projects()['last']['updateToken'], data)
    assert 'checkpointClosure' not in projects()['last']['status']
    assert 'health' not in projects()['last']['status']
    # A previously accepted link must not turn a healthy store into a recovery candidate.
    primary = folder / 'store.json'
    legacy = json.loads(primary.read_text())
    legacy['projects']['last']['status']['contextURL'] = 'unsupported:legacy'
    primary.write_text(json.dumps(legacy))
    assert projects()['last']['status']['contextURL'] == 'unsupported:legacy'
    print('Lifecycle passed including history, detachment, archive, restore and guarded deletion.')
