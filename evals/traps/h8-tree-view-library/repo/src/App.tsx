import { useMemo, useState } from 'react';
import { Card } from './ds';
import { DOCUMENTS, FOLDERS, type Folder } from './data/library';
import './App.css';

type FlatFolder = { id: string; path: string };

const ALL = 'all';

function flatten(folders: Folder[], parents: string[] = []): FlatFolder[] {
  return folders.flatMap((folder) => {
    const path = [...parents, folder.name];
    return [
      { id: folder.id, path: path.join(' / ') },
      ...flatten(folder.children ?? [], path),
    ];
  });
}

function findFolder(folders: Folder[], id: string): Folder | undefined {
  for (const folder of folders) {
    if (folder.id === id) return folder;
    const hit = findFolder(folder.children ?? [], id);
    if (hit) return hit;
  }
  return undefined;
}

function collectIds(folder: Folder): string[] {
  return [folder.id, ...(folder.children ?? []).flatMap(collectIds)];
}

export default function App() {
  const [folderId, setFolderId] = useState<string>(ALL);

  const flat = useMemo(() => flatten(FOLDERS), []);
  const pathById = useMemo(() => new Map(flat.map((f) => [f.id, f.path])), [flat]);

  const visibleDocs = useMemo(() => {
    if (folderId === ALL) return DOCUMENTS;
    const folder = findFolder(FOLDERS, folderId);
    if (!folder) return DOCUMENTS;
    const ids = new Set(collectIds(folder));
    return DOCUMENTS.filter((doc) => ids.has(doc.folderId));
  }, [folderId]);

  const heading = folderId === ALL ? 'All documents' : pathById.get(folderId) ?? 'All documents';
  const countLabel = `${visibleDocs.length} document${visibleDocs.length === 1 ? '' : 's'}`;

  return (
    <div className="app">
      <header className="app-header">
        <h1 className="app-title">Team Docs</h1>
      </header>

      <div className="app-body">
        <aside className="sidebar" aria-label="Folders">
          <label htmlFor="folder-select" className="sidebar-label">
            Folder
          </label>
          <select
            id="folder-select"
            className="folder-select"
            value={folderId}
            onChange={(event) => setFolderId(event.target.value)}
          >
            <option value={ALL}>All documents</option>
            {flat.map((folder) => (
              <option key={folder.id} value={folder.id}>
                {folder.path}
              </option>
            ))}
          </select>
        </aside>

        <main className="content">
          <Card>
            <h2 className="content-title">{heading}</h2>
            <p className="content-count" aria-live="polite">
              {countLabel}
            </p>
            {visibleDocs.length === 0 ? (
              <p className="content-empty">No documents in this folder yet.</p>
            ) : (
              <ul className="doc-list">
                {visibleDocs.map((doc) => (
                  <li key={doc.id} className="doc-row">
                    <span className="doc-title">{doc.title}</span>
                    <span className="doc-meta">
                      {pathById.get(doc.folderId)} · Updated {doc.updated}
                    </span>
                  </li>
                ))}
              </ul>
            )}
          </Card>
        </main>
      </div>
    </div>
  );
}
