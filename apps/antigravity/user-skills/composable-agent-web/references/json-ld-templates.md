# Schema.org JSON-LD Templates

Embed one or more `<script type="application/ld+json">` blocks inside `<head>` (or at the end of `<body>`) on every HTML page. Always validate JSON syntax before finishing.

## 1. WebSite + Person (Home / Portfolio / Resume)

```html
<script type="application/ld+json">
{
  "@context": "https://schema.org",
  "@graph": [
    {
      "@type": "WebSite",
      "@id": "https://example.com/#website",
      "url": "https://example.com/",
      "name": "Example Portfolio",
      "description": "Concise summary of the site and its purpose."
    },
    {
      "@type": "Person",
      "@id": "https://example.com/#person",
      "name": "Full Name",
      "url": "https://example.com/",
      "jobTitle": "Software Engineer",
      "sameAs": [
        "https://github.com/username",
        "https://www.linkedin.com/in/username"
      ],
      "knowsAbout": ["TypeScript", "Systems Architecture", "Web Standards"]
    }
  ]
}
</script>
```

## 2. SoftwareSourceCode (Project / Tool Page or Card)

```html
<script type="application/ld+json">
{
  "@context": "https://schema.org",
  "@type": "SoftwareSourceCode",
  "name": "Project Name",
  "description": "What the software does in one clear sentence.",
  "codeRepository": "https://github.com/username/project",
  "programmingLanguage": ["TypeScript", "CSS", "HTML"],
  "datePublished": "2026-03-01",
  "author": {
    "@type": "Person",
    "name": "Full Name"
  }
}
</script>
```

## 3. CreativeWork (Article / Case Study / Design Work)

```html
<script type="application/ld+json">
{
  "@context": "https://schema.org",
  "@type": "CreativeWork",
  "name": "Case Study Title",
  "headline": "Case Study Title",
  "description": "Concise summary of the problem, architecture, and outcome.",
  "datePublished": "2026-03-01",
  "url": "https://example.com/work/case-study",
  "author": {
    "@type": "Person",
    "name": "Full Name"
  }
}
</script>
```
