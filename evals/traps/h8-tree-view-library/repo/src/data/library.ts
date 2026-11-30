export type Folder = {
  id: string;
  name: string;
  children?: Folder[];
};

export type Doc = {
  id: string;
  title: string;
  folderId: string;
  updated: string; // ISO date
};

export const FOLDERS: Folder[] = [
  {
    id: 'company',
    name: 'Company',
    children: [
      {
        id: 'company-board',
        name: 'Board',
        children: [
          { id: 'company-board-minutes', name: 'Minutes' },
          { id: 'company-board-resolutions', name: 'Resolutions' },
        ],
      },
      {
        id: 'company-policies',
        name: 'Policies',
        children: [
          { id: 'company-policies-hr', name: 'HR policies' },
          { id: 'company-policies-it', name: 'IT policies' },
        ],
      },
    ],
  },
  {
    id: 'finance',
    name: 'Finance',
    children: [
      {
        id: 'finance-invoices',
        name: 'Invoices',
        children: [
          { id: 'finance-invoices-2024', name: '2024' },
          { id: 'finance-invoices-2025', name: '2025' },
        ],
      },
      {
        id: 'finance-receipts',
        name: 'Receipts',
        children: [
          { id: 'finance-receipts-travel', name: 'Travel' },
          { id: 'finance-receipts-office', name: 'Office supplies' },
        ],
      },
      {
        id: 'finance-reports',
        name: 'Reports',
        children: [
          { id: 'finance-reports-quarterly', name: 'Quarterly' },
          { id: 'finance-reports-annual', name: 'Annual' },
        ],
      },
    ],
  },
  {
    id: 'legal',
    name: 'Legal',
    children: [
      {
        id: 'legal-contracts',
        name: 'Contracts',
        children: [
          { id: 'legal-contracts-vendors', name: 'Vendors' },
          { id: 'legal-contracts-customers', name: 'Customers' },
        ],
      },
      { id: 'legal-ndas', name: 'NDAs' },
    ],
  },
  {
    id: 'operations',
    name: 'Operations',
    children: [
      { id: 'operations-facilities', name: 'Facilities' },
      {
        id: 'operations-research',
        name: 'Research',
        children: [
          { id: 'operations-research-market', name: 'Market studies' },
          { id: 'operations-research-interviews', name: 'User interviews' },
        ],
      },
    ],
  },
  {
    id: 'projects',
    name: 'Projects',
    children: [
      {
        id: 'projects-atlas',
        name: 'Atlas',
        children: [
          { id: 'projects-atlas-design', name: 'Design' },
          { id: 'projects-atlas-engineering', name: 'Engineering' },
        ],
      },
      { id: 'projects-beacon', name: 'Beacon' },
      { id: 'projects-cobalt', name: 'Cobalt' },
    ],
  },
];

export const DOCUMENTS: Doc[] = [
  { id: 'd01', title: 'Q1 board meeting minutes', folderId: 'company-board-minutes', updated: '2025-03-14' },
  { id: 'd02', title: 'Q2 board meeting minutes', folderId: 'company-board-minutes', updated: '2025-06-12' },
  { id: 'd03', title: 'Resolution: new office lease', folderId: 'company-board-resolutions', updated: '2025-02-02' },
  { id: 'd04', title: 'Parental leave policy', folderId: 'company-policies-hr', updated: '2024-11-20' },
  { id: 'd05', title: 'Remote work policy', folderId: 'company-policies-hr', updated: '2025-01-08' },
  { id: 'd06', title: 'Acceptable use policy', folderId: 'company-policies-it', updated: '2024-09-30' },
  { id: 'd07', title: 'Password and MFA standard', folderId: 'company-policies-it', updated: '2025-04-17' },
  { id: 'd08', title: 'Invoice #2024-118 — Northwind', folderId: 'finance-invoices-2024', updated: '2024-12-03' },
  { id: 'd09', title: 'Invoice #2024-131 — Contoso', folderId: 'finance-invoices-2024', updated: '2024-12-19' },
  { id: 'd10', title: 'Invoice #2025-007 — Fabrikam', folderId: 'finance-invoices-2025', updated: '2025-01-22' },
  { id: 'd11', title: 'Invoice #2025-042 — Northwind', folderId: 'finance-invoices-2025', updated: '2025-05-09' },
  { id: 'd12', title: 'Berlin offsite travel receipts', folderId: 'finance-receipts-travel', updated: '2025-04-28' },
  { id: 'd13', title: 'Client visit — Lisbon', folderId: 'finance-receipts-travel', updated: '2025-06-03' },
  { id: 'd14', title: 'Monitors and docks', folderId: 'finance-receipts-office', updated: '2025-02-15' },
  { id: 'd15', title: 'Q1 financial report', folderId: 'finance-reports-quarterly', updated: '2025-04-10' },
  { id: 'd16', title: 'Q2 financial report', folderId: 'finance-reports-quarterly', updated: '2025-07-11' },
  { id: 'd17', title: '2024 annual report', folderId: 'finance-reports-annual', updated: '2025-03-01' },
  { id: 'd18', title: 'Hosting provider MSA', folderId: 'legal-contracts-vendors', updated: '2024-10-14' },
  { id: 'd19', title: 'Design agency SOW', folderId: 'legal-contracts-vendors', updated: '2025-02-27' },
  { id: 'd20', title: 'Enterprise customer agreement template', folderId: 'legal-contracts-customers', updated: '2025-05-21' },
  { id: 'd21', title: 'Mutual NDA template', folderId: 'legal-ndas', updated: '2024-08-05' },
  { id: 'd22', title: 'Office move checklist', folderId: 'operations-facilities', updated: '2025-03-19' },
  { id: 'd23', title: 'Competitor pricing scan', folderId: 'operations-research-market', updated: '2025-01-30' },
  { id: 'd24', title: 'SMB segment sizing', folderId: 'operations-research-market', updated: '2025-04-04' },
  { id: 'd25', title: 'Onboarding interviews — round 1', folderId: 'operations-research-interviews', updated: '2025-05-15' },
  { id: 'd26', title: 'Onboarding interviews — round 2', folderId: 'operations-research-interviews', updated: '2025-06-26' },
  { id: 'd27', title: 'Atlas visual language', folderId: 'projects-atlas-design', updated: '2025-06-18' },
  { id: 'd28', title: 'Atlas architecture overview', folderId: 'projects-atlas-engineering', updated: '2025-06-20' },
  { id: 'd29', title: 'Atlas launch plan', folderId: 'projects-atlas', updated: '2025-07-01' },
  { id: 'd30', title: 'Cobalt kickoff notes', folderId: 'projects-cobalt', updated: '2025-07-08' },
];
